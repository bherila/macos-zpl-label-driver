import Foundation
import LabelCore
import XCTest
@testable import LabelScheduler

/// Outside the class, where `bind` and `socket` would name members of the test case.
private func bindSocketWithoutListening(at path: String) -> Int32 {
    #if os(Linux)
    let descriptor = socket(AF_UNIX, Int32(SOCK_STREAM.rawValue), 0)
    #else
    let descriptor = socket(AF_UNIX, SOCK_STREAM, 0)
    #endif
    var address = sockaddr_un()
    address.sun_family = sa_family_t(AF_UNIX)
    withUnsafeMutableBytes(of: &address.sun_path) { $0.copyBytes(from: path.utf8) }
    let bound = withUnsafePointer(to: &address) {
        $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
            bind(descriptor, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
        }
    }
    return bound == 0 ? descriptor : -1
}

/// The live tests change a scheduler, so they run only when
/// scripts/test-scheduler-queue.sh names one in LABEL_TEST_SCHEDULER.
final class SchedulerQueueOperationsTests: XCTestCase {
    private var folder: URL!
    private var socket = "/nonexistent/scheduler"
    private var owner: UInt32 = 0

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.resolvingSymlinksInPath()
            .appendingPathComponent("label-scheduler-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
    }

    override func tearDownWithError() throws { try FileManager.default.removeItem(at: folder) }

    private func useLiveScheduler() throws {
        guard let path = ProcessInfo.processInfo.environment["LABEL_TEST_SCHEDULER"] else {
            throw XCTSkip("needs scripts/test-scheduler-queue.sh")
        }
        socket = path
        var info = stat()
        XCTAssertEqual(lstat(path, &info), 0)
        owner = info.st_uid
    }

    /// Not a digest anyone should use: enough to tell these files apart.
    private static func digest(_ bytes: [UInt8]) -> String {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in bytes { hash = (hash ^ UInt64(byte)) &* 0x100_0000_01b3 }
        return String(repeating: "0", count: 48) + String(repeating: "0", count: 16 - String(hash, radix: 16).count)
            + String(hash, radix: 16)
    }

    private struct Setup {
        let name: FreshQueueName
        let intent: QueueInstallationIntent
        let operations: SchedulerQueueOperations
        var description: SchedulerQueueDescriptionIdentity {
            get throws { try SchedulerQueueDescriptionIdentity(describedBy: intent.printerDescription) }
        }
        var filter: PrinterDescriptionFilterBinding {
            get throws { try PrinterDescriptionFilterBinding(invoking: intent.filter) }
        }
    }

    private func ppd(_ filter: String) -> String {
        """
        *PPD-Adobe: "4.3"
        *FormatVersion: "4.3"
        *FileVersion: "1.0"
        *LanguageVersion: English
        *LanguageEncoding: ISOLatin1
        *PCFileName: "LABEL.PPD"
        *Manufacturer: "Label"
        *Product: "(Label)"
        *ModelName: "Label Test"
        *ShortNickName: "Label Test"
        *NickName: "Label Test"
        *PSVersion: "(3010.000) 0"
        *LanguageLevel: "3"
        *ColorDevice: False
        *DefaultColorSpace: Gray
        *FileSystem: False
        *cupsVersion: 2.3
        *cupsFilter: "application/pdf 0 \(filter)"
        *OpenUI *PageSize/Media Size: PickOne
        *OrderDependency: 10 AnySetup *PageSize
        *DefaultPageSize: w288h432
        *PageSize w288h432/4x6: "<</PageSize[288 432]>>setpagedevice"
        *CloseUI: *PageSize
        *OpenUI *PageRegion/Media Size: PickOne
        *OrderDependency: 10 AnySetup *PageRegion
        *DefaultPageRegion: w288h432
        *PageRegion w288h432/4x6: "<</PageSize[288 432]>>setpagedevice"
        *CloseUI: *PageRegion
        *DefaultImageableArea: w288h432
        *ImageableArea w288h432/4x6: "0 0 288 432"
        *DefaultPaperDimension: w288h432
        *PaperDimension w288h432/4x6: "288 432"

        """
    }

    private func setup(destination: QueueDestination = .inertDiscardSink) throws -> Setup {
        let root = folder.path
        func artifact(_ kind: QueueInstallationArtifactKind, _ suffix: String, _ mode: Int,
                      _ contents: String? = nil) throws -> PlannedFileArtifact {
            if let contents { try contents.write(toFile: root + suffix, atomically: false, encoding: .utf8) }
            return try PlannedFileArtifact(kind: kind, path: AbsolutePath(root + suffix), mode: POSIXMode(mode),
                                           contentSHA256: contents.map { Self.digest(Array($0.utf8)) })
        }
        let filter = try artifact(.filterExecutable, "/filter", 0o755, "#!/bin/sh\nexec cat\n")
        let name = try FreshQueueName(prefix: "LabelTest")
        let intent = try QueueInstallationIntent(
            queue: name.queue, destination: destination,
            protectedRoot: artifact(.protectedRoot, "", 0o755),
            ownershipRecord: artifact(.ownershipRecord, "/OWNERSHIP", 0o644), filter: filter,
            printerDescription: artifact(.printerDescription, "/label.ppd", 0o644, ppd(root + "/filter")),
            descriptionInvokesFilter: PrinterDescriptionFilterBinding(invoking: filter),
            stagingPolicy: QueueInstallationStagingPolicy(permittedStagingParents: [
                AbsolutePath(folder.deletingLastPathComponent().path)]))
        return Setup(name: name, intent: intent, operations: try SchedulerQueueOperations(
            intent: intent, name: name, displayName: "Label Test", sha256: Self.digest,
            socketPath: socket, socketOwner: owner))
    }

    private let token = try! SchedulerQueueIncarnation(token: String(repeating: "ab", count: 32))

    private func create(_ setup: Setup) throws -> SchedulerQueueAcquisition {
        let acquisition = try setup.operations.createQueue(
            setup.intent.queue, describedBy: setup.intent.printerDescription,
            deliveringTo: setup.intent.destination, incarnation: token)
        addTeardownBlock { [socket, name = setup.intent.queue.name] in
            _ = SchedulerCommand(socketPath: socket).run("lpadmin", ["-x", name])
        }
        return acquisition
    }

    private func remove(_ setup: Setup, token: SchedulerQueueIncarnation? = nil) throws -> SchedulerQueueRemoval {
        try setup.operations.removeQueue(
            setup.intent.queue, ifIncarnationMatches: token ?? self.token,
            andDestinationMatches: setup.intent.destination, andDescriptionMatches: setup.description,
            andFilterBindingMatches: setup.filter)
    }

    /// Changes the queue the way an administrator would.
    private func administer(_ tool: String, _ arguments: String..., on setup: Setup) {
        let named = tool == "lpadmin" ? ["-p", setup.intent.queue.name] + arguments
            : arguments + [setup.intent.queue.name]
        XCTAssertEqual(SchedulerCommand(socketPath: socket).run(tool, named), .succeeded)
    }

    private func ask(_ tool: String, _ arguments: String...) throws -> String {
        let process = Process(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/" + tool)
        process.arguments = ["-h", socket] + arguments
        process.environment = ["LC_ALL": "C"]
        process.standardOutput = output
        try process.run()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(decoding: data, as: UTF8.self)
    }

    private func accepts(_ setup: Setup) throws -> Bool {
        let name = setup.intent.queue.name, answer = try ask("lpstat", "-a", name)
        if answer.hasPrefix(name + " accepting requests") { return true }
        XCTAssertTrue(answer.hasPrefix(name + " not accepting requests"), answer)
        return false
    }

    // MARK: - Without a scheduler

    func testAnUnreachableOrUntrustedSchedulerIsNeverReadAsAnAbsentQueue() throws {
        let missing = try setup()
        XCTAssertEqual(missing.operations.observeQueue(missing.intent.queue), .queryFailed)
        XCTAssertEqual(missing.operations.removalReadiness(for: missing.intent.queue), .unknown)
        XCTAssertEqual(try remove(missing), .unknown)
        XCTAssertThrowsError(try create(missing)) {
            XCTAssertEqual($0 as? QueueInstallationError, .effectFailed)
        }
    }

    func testASchedulerThatDoesNotAnswerIsNeverReadAsAnAbsentQueue() throws {
        // Bound but not listening. The path is short because a socket's may not exceed 103 bytes.
        socket = "/tmp/label-" + UUID().uuidString.prefix(8)
        owner = geteuid()
        let descriptor = bindSocketWithoutListening(at: socket)
        defer { close(descriptor); unlink(socket) }
        XCTAssertGreaterThanOrEqual(descriptor, 0)
        let setup = try setup()
        XCTAssertEqual(setup.operations.observeQueue(setup.intent.queue), .queryFailed)
        XCTAssertEqual(setup.operations.removalReadiness(for: setup.intent.queue), .unknown)
    }

    func testAPrinterDestinationIsRefused() throws {
        let usb = try setup(destination: .usbDevice(USBDeviceDestination(
            vendorID: 1, productID: 2, identity: StableConnectionIdentity(opaqueValue: "example"))))
        XCTAssertThrowsError(try create(usb)) {
            XCTAssertEqual($0 as? QueueInstallationError, .invalidDestination)
        }
    }

    func testOnlyTheFreshNameCanInstall() throws {
        let setup = try setup()
        XCTAssertThrowsError(try SchedulerQueueOperations(
            installing: setup.intent, named: FreshQueueName(prefix: "LabelTest"), displayName: "Label",
            sha256: Self.digest)) {
            XCTAssertEqual($0 as? SchedulerQueueOperations.ConfigurationError, .queueNameNotFresh)
        }
        let manager = try SchedulerQueueOperations(managing: setup.intent, sha256: Self.digest)
        XCTAssertThrowsError(try manager.createQueue(
            setup.intent.queue, describedBy: setup.intent.printerDescription,
            deliveringTo: .inertDiscardSink, incarnation: token)) {
            XCTAssertEqual($0 as? QueueInstallationError, .preconditionsIntentMismatch)
        }
    }

    // MARK: - With a scheduler

    func testAQueueIsCreatedReadBackAndRemoved() throws {
        try useLiveScheduler()
        let before = try ask("lpstat", "-v", "-d")
        let setup = try setup(), queue = setup.intent.queue
        XCTAssertEqual(setup.operations.observeQueue(queue), .confirmedAbsent)
        XCTAssertEqual(setup.operations.removalReadiness(for: queue), .idle)

        XCTAssertEqual(try create(setup), .exclusiveCreation)
        XCTAssertEqual(setup.operations.observeQueue(queue), .present(SchedulerQueueState(
            incarnation: token, destination: .known(.inertDiscardSink),
            printerDescription: .known(try setup.description), invokedFilter: .known(try setup.filter))))
        XCTAssertFalse(try accepts(setup))
        XCTAssertTrue(try ask("lpstat", "-p", queue.name).contains("disabled"))
        XCTAssertTrue(try ask("lpstat", "-l", "-p", queue.name).contains("Description: Label Test"))
        XCTAssertThrowsError(try create(setup), "a second create must not modify the first queue")

        XCTAssertEqual(try remove(setup), .removed)
        XCTAssertEqual(setup.operations.observeQueue(queue), .confirmedAbsent)
        XCTAssertEqual(try ask("lpstat", "-v", "-d"), before)
    }

    func testAChangedQueueIsNotRemoved() throws {
        try useLiveScheduler()
        let changes: [(SchedulerQueueRemoval, (Setup) throws -> Void)] = [
            (.incarnationChanged, { self.administer(
                "lpadmin", "-o", "labeldriver-install-default=" + String(repeating: "cd", count: 32), on: $0) }),
            (.destinationChanged, { self.administer("lpadmin", "-v", "ipp://127.0.0.1:9/other", on: $0) }),
            (.descriptionChanged, { setup in
                let other = self.folder.appendingPathComponent("other.ppd")
                try (self.ppd(self.folder.path + "/filter") + "*% changed\n")
                    .write(to: other, atomically: false, encoding: .utf8)
                self.administer("lpadmin", "-P", other.path, on: setup)
            }),
            (.filterBindingChanged, { _ in
                try "changed".write(to: self.folder.appendingPathComponent("filter"), atomically: false, encoding: .utf8)
            }),
        ]
        for (expected, change) in changes {
            let setup = try setup()
            XCTAssertEqual(try create(setup), .exclusiveCreation)
            administer("cupsaccept", on: setup)
            try change(setup)
            XCTAssertEqual(try remove(setup), expected)
            XCTAssertTrue(try accepts(setup))
        }
    }

    func testAQueueWithAJobIsNotRemovedAndKeepsAcceptingJobs() throws {
        try useLiveScheduler()
        let setup = try setup(), queue = setup.intent.queue
        XCTAssertEqual(try create(setup), .exclusiveCreation)
        administer("cupsaccept", on: setup)
        let job = folder.appendingPathComponent("job.pdf")
        try "%PDF-1.4\n%%EOF\n".write(to: job, atomically: false, encoding: .utf8)
        // The queue is stopped, so the job waits.
        XCTAssertTrue(try ask("lp", "-d", queue.name, job.path).contains("request id"))
        XCTAssertEqual(setup.operations.removalReadiness(for: queue), .jobsOutstanding)
        XCTAssertThrowsError(try remove(setup)) {
            XCTAssertEqual($0 as? QueueInstallationError, .effectFailed)
        }
        XCTAssertTrue(try accepts(setup))
        _ = try ask("cancel", "-a", queue.name)
        XCTAssertEqual(try remove(setup), .removed)
    }

    func testARefusedDescriptionLeavesNoQueue() throws {
        try useLiveScheduler()
        let setup = try setup()
        try FileManager.default.removeItem(at: folder.appendingPathComponent("label.ppd"))
        XCTAssertThrowsError(try create(setup)) {
            XCTAssertEqual($0 as? QueueInstallationError, .effectFailed)
        }
        XCTAssertEqual(setup.operations.observeQueue(setup.intent.queue), .confirmedAbsent)
    }

    func testASchedulerSocketOwnedBySomeoneElseIsNotAsked() throws {
        try useLiveScheduler()
        owner += 1
        let setup = try setup()
        XCTAssertEqual(setup.operations.observeQueue(setup.intent.queue), .queryFailed)
    }
}
