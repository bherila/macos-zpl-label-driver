import Darwin
import Foundation
import LabelCore
import LabelMac
import XCTest
@testable import LabelInstaller

/// Real files in a temporary folder, as whoever runs the tests, with a queue that exists only in memory.
final class QueueInstallationFilesTests: XCTestCase {
    private var parent: URL!
    private var root: URL { parent.appendingPathComponent("Payload") }

    override func setUpWithError() throws {
        let path = try XCTUnwrap(realpath(NSTemporaryDirectory(), nil))
        defer { free(path) }
        parent = URL(fileURLWithPath: String(cString: path)).appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        XCTAssertEqual(chown(parent.path, geteuid(), getegid()), 0)
        XCTAssertEqual(chmod(parent.path, 0o755), 0)
    }

    override func tearDownWithError() throws { try FileManager.default.removeItem(at: parent) }

    /// Signed by Apple, so its signature is valid wherever it is copied.
    private static let signed = try! Data(contentsOf: URL(fileURLWithPath: "/usr/bin/true"))
    private static let description = Data("*PPD-Adobe: \"4.3\"\n".utf8)

    private func intent(filter: Data = signed) throws -> QueueInstallationIntent {
        try installationIntent(root: root.path, queue: PlannedSchedulerQueue(name: "Test"),
                               filter: filter, description: Self.description)
    }

    /// Stands in for the scheduler, which outlives any one sink.
    final class Scheduler {
        var queue: SchedulerQueueState?
        var hasJobs = false
    }

    struct Sink: ManagedQueueInstallationSink {
        let files: QueueInstallationFiles
        var scheduler = Scheduler()
        let filter: PlannedFileArtifact

        func observeQueue(_: PlannedSchedulerQueue) -> SchedulerQueueObservation {
            scheduler.queue.map { .present($0) } ?? .confirmedAbsent
        }
        func removalReadiness(for _: PlannedSchedulerQueue) -> QueueRemovalReadiness {
            scheduler.hasJobs ? .jobsOutstanding : .idle
        }
        mutating func createQueue(
            _: PlannedSchedulerQueue, describedBy description: PlannedFileArtifact,
            deliveringTo destination: QueueDestination, incarnation: SchedulerQueueIncarnation
        ) throws -> SchedulerQueueAcquisition {
            scheduler.queue = SchedulerQueueState(
                incarnation: incarnation, destination: .known(destination),
                printerDescription: .known(try SchedulerQueueDescriptionIdentity(describedBy: description)),
                invokedFilter: .known(try PrinterDescriptionFilterBinding(invoking: filter)))
            return .exclusiveCreation
        }
        mutating func removeQueue(
            _: PlannedSchedulerQueue, ifIncarnationMatches _: SchedulerQueueIncarnation,
            andDestinationMatches _: QueueDestination, andDescriptionMatches _: SchedulerQueueDescriptionIdentity,
            andFilterBindingMatches _: PrinterDescriptionFilterBinding
        ) throws -> SchedulerQueueRemoval {
            scheduler.queue = nil
            return .removed
        }
        func observeFile(at path: AbsolutePath) -> FileArtifactObservation { files.observeFile(at: path) }
        func createProtectedRoot(
            _ artifact: PlannedFileArtifact, inside parent: AbsolutePath,
            ifParentIdentityMatches identity: DirectoryIdentity
        ) throws -> ProtectedRootReservation {
            try files.createProtectedRoot(artifact, inside: parent, ifParentIdentityMatches: identity)
        }
        func createFile(_ artifact: PlannedFileArtifact) throws -> FileArtifactCreation {
            try files.createFile(artifact)
        }
        func persistOwnershipRecord(
            _ text: String, replacing previous: String?, at artifact: PlannedFileArtifact
        ) throws -> JournalDurability {
            try files.persistOwnershipRecord(text, replacing: previous, at: artifact)
        }
        func readOwnershipRecord(
            at artifact: PlannedFileArtifact, maximumByteCount: Int
        ) -> OwnershipRecordObservation {
            files.readOwnershipRecord(at: artifact, maximumByteCount: maximumByteCount)
        }
        func removeFile(_ artifact: PlannedFileArtifact) throws -> FileArtifactRemoval {
            try files.removeFile(artifact)
        }
        func removeEmptyDirectory(_ artifact: PlannedFileArtifact) throws -> FileArtifactRemoval {
            try files.removeEmptyDirectory(artifact)
        }
        func removeProtectedRootWithJournal(
            _ root: PlannedFileArtifact, journal: PlannedFileArtifact, ifJournalContentsMatch contents: String
        ) throws -> FileArtifactRemoval {
            try files.removeProtectedRootWithJournal(root, journal: journal, ifJournalContentsMatch: contents)
        }
    }

    private struct NoLock: QueueInstallationLock {
        func withExclusiveAccess<T>(_ operation: () throws -> T) throws -> T { try operation() }
    }
    private let coordinator = QueueInstallationCoordinator(lock: NoLock())

    private func files(_ intent: QueueInstallationIntent, filter: Data = signed) throws -> QueueInstallationFiles {
        try QueueInstallationFiles(intent: intent, payload: (filter, Self.description),
                                   owner: geteuid(), group: getegid())
    }

    private func sink(_ intent: QueueInstallationIntent, filter: Data = signed) throws -> Sink {
        Sink(files: try files(intent, filter: filter), filter: intent.filter)
    }

    private func names(_ folder: URL) throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
    }

    private func mode(_ name: String) throws -> Int {
        try XCTUnwrap(FileManager.default.attributesOfItem(
            atPath: root.appendingPathComponent(name).path)[.posixPermissions] as? Int)
    }

    /// Installs, then returns what is needed to remove it.
    private func installed(_ sink: inout Sink, _ intent: QueueInstallationIntent) throws -> QueueInstallationTransactionID {
        let outcome = try coordinator.install(intent, using: &sink)
        XCTAssertTrue(outcome.isCompleted, "\(outcome)")
        return outcome.record.transactionID
    }

    private func uninstall(
        _ sink: inout Sink, _ intent: QueueInstallationIntent, _ id: QueueInstallationTransactionID
    ) throws -> QueueInstallationOutcome {
        try coordinator.recover(intent, transactionID: id, authority: .recordValidated, using: &sink)
    }

    func testInstallWritesExactlyThePlannedFilesAndUninstallRemovesThem() throws {
        let intent = try intent()
        var sink = try sink(intent)
        let id = try installed(&sink, intent)
        XCTAssertEqual(try names(parent), ["Payload"])
        XCTAssertEqual(try names(root), ["OWNERSHIP", "filter", "label.ppd"])
        XCTAssertEqual(try Data(contentsOf: root.appendingPathComponent("filter")), Self.signed)
        XCTAssertEqual(try Data(contentsOf: root.appendingPathComponent("label.ppd")), Self.description)
        XCTAssertEqual([try mode(""), try mode("filter"), try mode("label.ppd")], [0o755, 0o755, 0o644])

        // A later run knows only the plan and the receipt on disk.
        var later = Sink(files: try QueueInstallationFiles(intent: intent, payload: nil, owner: geteuid(), group: getegid()),
                         scheduler: sink.scheduler, filter: intent.filter)
        guard case .rolledBack = try uninstall(&later, intent, id) else { return XCTFail("not removed") }
        XCTAssertEqual(try names(parent), [])
    }

    func testAnUnsignedFilterNeverGetsAQueueAndIsLeftForAManualCheck() throws {
        let script = Data("#!/bin/sh\n".utf8), intent = try intent(filter: script)
        var sink = try sink(intent, filter: script)
        XCTAssertThrowsError(try coordinator.install(intent, using: &sink)) {
            guard case let .installationFailed(reason, _)? = $0 as? QueueCoordinationError else {
                return XCTFail("\($0)")
            }
            XCTAssertEqual(reason, .stagedArtifactInvalid(.filterExecutable, .codeSignatureInvalid))
        }
        XCTAssertNil(sink.scheduler.queue)
        // Its cleanup refuses a file that fails validation, so the folder stays and is reported.
        XCTAssertEqual(try names(root), ["OWNERSHIP", "filter"])
    }

    func testContentsThatAreNotThePlannedOnesNeverReachTheDisk() throws {
        XCTAssertThrowsError(try files(intent(), filter: Data("other".utf8))) {
            XCTAssertEqual($0 as? QueueInstallationFiles.PayloadError, .digestMismatch(.filterExecutable))
        }
        XCTAssertEqual(try names(parent), [])
    }

    func testAnExistingRootIsLeftAlone() throws {
        let intent = try intent()
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        try Data("mine".utf8).write(to: root.appendingPathComponent("filter"))
        var sink = try sink(intent)
        XCTAssertThrowsError(try coordinator.install(intent, using: &sink))
        let identity = try parentIdentity(sink.files, intent)
        XCTAssertThrowsError(try sink.createProtectedRoot(
            intent.protectedRoot, inside: intent.stagingParent, ifParentIdentityMatches: identity))
        XCTAssertEqual(try Data(contentsOf: root.appendingPathComponent("filter")), Data("mine".utf8))
        XCTAssertEqual(try names(root), ["filter"])
    }

    private func parentIdentity(_ files: QueueInstallationFiles, _ intent: QueueInstallationIntent) throws -> DirectoryIdentity {
        guard case let .present(state) = files.observeFile(at: intent.stagingParent),
              case let .known(identity) = state.directoryIdentity else { throw XCTSkip("unreadable parent") }
        return identity
    }

    func testAReplacedParentReceivesNothing() throws {
        let intent = try intent(), files = try files(intent)
        let identity = try parentIdentity(files, intent)
        let moved = parent.appendingPathExtension("moved")
        try FileManager.default.moveItem(at: parent, to: moved)
        defer { try? FileManager.default.removeItem(at: moved) }
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        XCTAssertEqual(try files.createProtectedRoot(
            intent.protectedRoot, inside: intent.stagingParent, ifParentIdentityMatches: identity), .parentIdentityChanged)
        XCTAssertEqual(try names(parent) + names(moved), [])
    }

    func testAnOccupiedPathIsNeitherOverwrittenNorFollowed() throws {
        let intent = try intent(), files = try files(intent)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        let target = parent.appendingPathComponent("target"), link = root.appendingPathComponent("filter")
        try Data("target".utf8).write(to: target)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)
        XCTAssertEqual(try files.createFile(intent.filter), .alreadyPresent)
        guard case let .present(state) = files.observeFile(at: intent.filter.path) else { return XCTFail("unread") }
        XCTAssertEqual(state.kind, .symbolicLink)
        XCTAssertEqual(try files.removeFile(intent.filter), .artifactChanged)
        XCTAssertEqual(try Data(contentsOf: target), Data("target".utf8))
        XCTAssertEqual(try names(root), ["filter"])

        // A link in the middle of the path is not followed either.
        try FileManager.default.removeItem(at: link)
        let real = parent.appendingPathComponent("real")
        try FileManager.default.moveItem(at: root, to: real)
        try FileManager.default.createSymbolicLink(at: root, withDestinationURL: real)
        XCTAssertThrowsError(try files.createFile(intent.filter))
        XCTAssertEqual(files.observeFile(at: intent.filter.path), .queryFailed)
        XCTAssertEqual(try names(real), [])
    }

    func testAChangedFileOrAnExtraOneStopsTheUninstall() throws {
        let changes: [(URL) throws -> Void] = [
            { try Data("changed".utf8).write(to: $0.appendingPathComponent("label.ppd")) },
            { XCTAssertEqual(chmod($0.appendingPathComponent("filter").path, 0o777), 0) },
            { try Data("extra".utf8).write(to: $0.appendingPathComponent("extra")) },
            { try self.addAccessEntry(to: $0.appendingPathComponent("filter")) },
        ]
        for (index, change) in changes.enumerated() {
            let intent = try intent()
            var sink = try sink(intent)
            let id = try installed(&sink, intent)
            try change(root)
            let outcome = try uninstall(&sink, intent, id)
            XCTAssertTrue(outcome.requiresManualRecovery, "change \(index): \(outcome)")
            XCTAssertTrue(try names(root).contains("OWNERSHIP"), "change \(index)")
            if index == 2 { XCTAssertEqual(try names(root), ["OWNERSHIP", "extra"]) }
            try FileManager.default.removeItem(at: root)
        }
    }

    private func addAccessEntry(to file: URL) throws {
        let chmod = try Process.run(URL(fileURLWithPath: "/bin/chmod"), arguments: ["+a", "everyone allow write", file.path])
        chmod.waitUntilExit()
        XCTAssertEqual(chmod.terminationStatus, 0)
    }

    func testARootThatIsNotEmptyIsNotRemoved() throws {
        let intent = try intent(), files = try files(intent)
        XCTAssertEqual(try files.createProtectedRoot(
            intent.protectedRoot, inside: intent.stagingParent,
            ifParentIdentityMatches: parentIdentity(files, intent)), .reserved(try parentIdentity(files, intent)))
        try Data("extra".utf8).write(to: root.appendingPathComponent("extra"))
        XCTAssertEqual(try files.removeEmptyDirectory(intent.protectedRoot), .artifactChanged)
        XCTAssertEqual(try names(root), ["extra"])
        try FileManager.default.removeItem(at: root.appendingPathComponent("extra"))
        XCTAssertEqual(try files.removeEmptyDirectory(intent.protectedRoot), .removed)
    }

    /// The transaction checks a file before asking for its removal. This is the removal's own check.
    func testRemovalItselfRefusesAChangedFileOrFolder() throws {
        let intent = try intent(), files = try files(intent)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        let description = root.appendingPathComponent("label.ppd")
        try Data("changed".utf8).write(to: description)
        XCTAssertEqual(chmod(description.path, 0o644), 0)
        XCTAssertEqual(try files.removeFile(intent.printerDescription), .artifactChanged)
        XCTAssertEqual(try Data(contentsOf: description), Data("changed".utf8))

        try FileManager.default.removeItem(at: description)
        XCTAssertEqual(chmod(root.path, 0o700), 0)
        XCTAssertEqual(try files.removeEmptyDirectory(intent.protectedRoot), .artifactChanged)
        XCTAssertEqual(try names(parent), ["Payload"])
    }

    func testAReceiptThatWasReplacedKeepsTheRoot() throws {
        let intent = try intent()
        var sink = try sink(intent)
        _ = try installed(&sink, intent)
        XCTAssertEqual(try sink.files.removeFile(intent.printerDescription), .removed)
        XCTAssertEqual(try sink.files.removeFile(intent.filter), .removed)
        XCTAssertEqual(try sink.files.removeProtectedRootWithJournal(
            intent.protectedRoot, journal: intent.ownershipRecord, ifJournalContentsMatch: "other"), .artifactChanged)
        XCTAssertEqual(try names(root), ["OWNERSHIP"])
    }

    func testAnotherUsersFilesAreNotReportedAsRoots() throws {
        let intent = try intent()
        // Run as root this checks nothing new, because every file here is root's.
        let files = try QueueInstallationFiles(intent: intent, payload: nil)
        guard case let .present(state) = files.observeFile(at: intent.stagingParent) else { return XCTFail("unread") }
        XCTAssertEqual(state.uid, Int(geteuid()))
        XCTAssertEqual(state.gid, Int(getegid()))
    }
}

func installationIntent(
    root: String, queue: PlannedSchedulerQueue, filter: Data, description: Data
) throws -> QueueInstallationIntent {
    func artifact(_ kind: QueueInstallationArtifactKind, _ suffix: String, _ mode: Int, _ data: Data? = nil) throws
        -> PlannedFileArtifact {
        try PlannedFileArtifact(kind: kind, path: AbsolutePath(root + suffix), mode: POSIXMode(mode),
                                contentSHA256: data.map(QueueInstallationFiles.digest))
    }
    let planned = try artifact(.filterExecutable, "/filter", 0o755, filter)
    let folder = try artifact(.protectedRoot, "", 0o755)
    return try QueueInstallationIntent(
        queue: queue, destination: .inertDiscardSink, protectedRoot: folder,
        ownershipRecord: artifact(.ownershipRecord, "/OWNERSHIP", 0o644), filter: planned,
        printerDescription: artifact(.printerDescription, "/label.ppd", 0o644, description),
        descriptionInvokesFilter: PrinterDescriptionFilterBinding(invoking: planned),
        stagingPolicy: QueueInstallationStagingPolicy(permittedStagingParents: [XCTUnwrap(folder.path.parent)]))
}
