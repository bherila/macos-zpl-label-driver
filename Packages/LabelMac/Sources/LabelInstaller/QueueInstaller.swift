import Darwin
import Foundation
import LabelCore
import LabelMac
import LabelScheduler
import Security

/// Installs and removes the test queue, which discards its jobs, for the package that carries it.
///
/// Every path is fixed here. A receipt is believed only if it describes exactly these files, so
/// it can supply the queue's name and the files' digests but never choose what is removed.
public struct QueueInstaller {
    public enum Failure: Error, Equatable {
        case needsAdministrator
        case alreadyInstalled
        case payloadUnusable(String)
        case notInstalled(QueueInstallationError)
        case busy
        case jobsOutstanding
        /// Something is not as this installer left it, so nothing more was changed.
        case needsManualCheck(String)
    }

    public static let toolName = "label-queue-installer"
    public static let packageIdentifier = "io.github.bherila.macos-zpl-label-driver.test-queue"
    static let queuePrefix = "LabelTestQueue"
    static let displayName = "Label Test Queue - DISCARDS JOBS"

    private let root: String
    private let supportFolder: String
    private let lock: MacQueueInstallationLock
    private let user: uid_t
    private let makeSink: (QueueInstallationIntent, Fresh?) throws -> any ManagedQueueInstallationSink
    private let forgetPackage: () throws -> Void

    struct Fresh {
        let name: FreshQueueName
        let filter: Data
        let description: Data
    }

    public init() {
        root = "/Library/Printers/LabelPrinterDriver-TestQueue"
        supportFolder = MacQueueInstallationLock.folder
        lock = MacQueueInstallationLock()
        user = 0
        makeSink = { intent, fresh in
            guard let fresh else { return try MacQueueInstallationSink(managing: intent) }
            return try MacQueueInstallationSink(
                installing: intent, named: fresh.name, displayName: Self.displayName,
                filter: fresh.filter, printerDescription: fresh.description)
        }
        forgetPackage = Self.forgetPackage
    }

    /// A test runs the identical steps on its own folders, with a queue that exists only in memory.
    init(
        root: String, supportFolder: String, user: uid_t,
        makeSink: @escaping (QueueInstallationIntent, Fresh?) throws -> any ManagedQueueInstallationSink,
        forgetPackage: @escaping () throws -> Void
    ) {
        self.root = root
        self.supportFolder = supportFolder
        self.user = user
        self.makeSink = makeSink
        self.forgetPackage = forgetPackage
        lock = MacQueueInstallationLock(testDirectory: URL(fileURLWithPath: supportFolder))
    }

    func intent(queue: PlannedSchedulerQueue, filterDigest: String, descriptionDigest: String) throws
        -> QueueInstallationIntent {
        func artifact(_ kind: QueueInstallationArtifactKind, _ suffix: String, _ mode: Int, _ digest: String? = nil)
            throws -> PlannedFileArtifact {
            try PlannedFileArtifact(
                kind: kind, path: AbsolutePath(root + suffix), mode: POSIXMode(mode), contentSHA256: digest)
        }
        let folder = try artifact(.protectedRoot, "", 0o755)
        let filter = try artifact(.filterExecutable, "/labelcapture-filter", 0o755, filterDigest)
        guard let parent = folder.path.parent else { throw QueueInstallationError.invalidPath }
        return try QueueInstallationIntent(
            queue: queue, destination: .inertDiscardSink, protectedRoot: folder,
            ownershipRecord: artifact(.ownershipRecord, "/OWNERSHIP", 0o644), filter: filter,
            printerDescription: artifact(.printerDescription, "/label.ppd", 0o644, descriptionDigest),
            descriptionInvokesFilter: PrinterDescriptionFilterBinding(invoking: filter),
            stagingPolicy: QueueInstallationStagingPolicy(permittedStagingParents: [parent]))
    }

    // MARK: - Installing

    /// - Parameter payload: a folder with `labelcapture-filter` and `label.ppd`.
    /// - Returns: the new queue's name.
    public func install(from payload: URL) throws -> String {
        guard geteuid() == user else { throw Failure.needsAdministrator }
        guard isAbsent(root) else { throw Failure.alreadyInstalled }
        do {
            return try installQueue(from: payload)
        } catch {
            // With no folder left there is nothing to recover, so the package's own files go too.
            if isAbsent(root) { try? removeSupport() }
            throw error
        }
    }

    private func installQueue(from payload: URL) throws -> String {
        let filterFile = payload.appendingPathComponent("labelcapture-filter")
        guard isSigned(filterFile) else { throw Failure.payloadUnusable("the filter is not signed") }
        guard let filter = try? Data(contentsOf: filterFile),
              let description = try? Data(contentsOf: payload.appendingPathComponent("label.ppd"))
        else { throw Failure.payloadUnusable("a file is missing") }
        let name = try FreshQueueName(prefix: Self.queuePrefix)
        let intent = try intent(queue: name.queue, filterDigest: QueueInstallationFiles.digest(filter),
                                descriptionDigest: QueueInstallationFiles.digest(description))
        guard PrinterDescriptionProgram.path(in: [UInt8](description)) == intent.filter.path else {
            throw Failure.payloadUnusable("the printer description runs something else")
        }
        var sink = try makeSink(intent, Fresh(name: name, filter: filter, description: description))
        do {
            guard try QueueInstallationCoordinator(lock: lock).install(intent, using: &sink).isCompleted else {
                throw Failure.needsManualCheck("the installation did not finish")
            }
            return name.queue.name
        } catch let QueueCoordinationError.installationFailed(reason, outcome) {
            if outcome.requiresManualRecovery {
                throw Failure.needsManualCheck("the installation stopped halfway (\(reason))")
            }
            throw Failure.notInstalled(reason)
        } catch PhysicalDeviceLeaseError.alreadyHeld {
            throw Failure.busy
        }
    }

    private func isSigned(_ file: URL) -> Bool {
        var code: SecStaticCode?
        return SecStaticCodeCreateWithPath(file as CFURL, [], &code) == errSecSuccess
            && code.map { SecStaticCodeCheckValidity(
                $0, SecCSFlags(rawValue: kSecCSCheckAllArchitectures | kSecCSStrictValidate), nil) } == errSecSuccess
    }

    // MARK: - Uninstalling

    /// Safe to repeat: it finishes what an interrupted run left.
    public func uninstall() throws {
        guard geteuid() == user else { throw Failure.needsAdministrator }
        do {
            if !isAbsent(root) { try removeInstallation() }
            try removeSupport()
        } catch PhysicalDeviceLeaseError.alreadyHeld {
            throw Failure.busy
        } catch let error as PhysicalDeviceLeaseError {
            throw Failure.needsManualCheck("\(supportFolder) is not as it was installed (\(error))")
        }
    }

    private func removeInstallation() throws {
        guard let record = try readReceipt() else {
            // Interrupted before the first receipt or after the last: an empty folder, or not ours to judge.
            guard rmdir(root) == 0 else { throw Failure.needsManualCheck("\(root) has no receipt") }
            return
        }
        var sink = try makeSink(record.intent, nil)
        do {
            let outcome = try QueueInstallationCoordinator(lock: lock).recover(
                record.intent, transactionID: record.transactionID, authority: .recordValidated, using: &sink)
            guard case .rolledBack = outcome else {
                throw Failure.needsManualCheck("the queue or a file was changed (\(reason(outcome)))")
            }
        } catch QueueCoordinationError.jobsOutstanding {
            throw Failure.jobsOutstanding
        } catch let error as QueueCoordinationError {
            throw Failure.needsManualCheck("\(error)")
        } catch let error as QueueInstallationError {
            throw Failure.needsManualCheck("\(error)")
        }
    }

    private func reason(_ outcome: QueueInstallationOutcome) -> String {
        if case let .residual(_, reason) = outcome { return "\(reason)" }
        return "unknown"
    }

    /// Nil when there is no receipt. Throws when there is one that does not describe this installation.
    private func readReceipt() throws -> QueueInstallationOwnershipRecord? {
        let folder = open(root, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW_ANY)
        guard folder >= 0 else { throw Failure.needsManualCheck("\(root) cannot be opened") }
        defer { close(folder) }
        let artifact = try PlannedFileArtifact(
            kind: .ownershipRecord, path: AbsolutePath(root + "/OWNERSHIP"), mode: POSIXMode(0o644),
            contentSHA256: nil)
        // An interrupted reservation can leave the folder with narrower permissions, and then it is empty.
        guard let journal = try? QueueInstallationJournal(directory: folder, artifact: artifact) else { return nil }
        let reading = journal.read(maximumByteCount: QueueInstallationOwnershipRecord.maximumEncodedByteCount)
        if case .confirmedAbsent = reading { return nil }
        guard case let .present(_, text) = reading,
              let record = try? QueueInstallationOwnershipRecord.decode(text), describesThisInstallation(record)
        else { throw Failure.needsManualCheck("the receipt in \(root) is not usable") }
        return record
    }

    private func describesThisInstallation(_ record: QueueInstallationOwnershipRecord) -> Bool {
        let name = record.intent.queue.name, prefix = Self.queuePrefix + "_"
        guard name.hasPrefix(prefix), name.utf8.count == prefix.utf8.count + 32,
              name.utf8.suffix(32).allSatisfy({ (0x30...0x39).contains($0) || (0x61...0x66).contains($0) }),
              let filter = record.intent.filter.contentSHA256,
              let description = record.intent.printerDescription.contentSHA256,
              let expected = try? intent(
                queue: record.intent.queue, filterDigest: filter, descriptionDigest: description)
        else { return false }
        return record.intent == expected
    }

    // MARK: - What the package itself put in place

    /// The package's receipt goes first. If this is interrupted, the tool is still there to run again.
    private func removeSupport() throws {
        guard !isAbsent(supportFolder) else { return try forgetPackage() }
        try lock.removeFolder(containing: Self.toolName) {
            guard isAbsent(root) else { throw Failure.alreadyInstalled }
            try forgetPackage()
        }
    }

    private static func forgetPackage() throws {
        guard let known = run("--pkgs") else {
            throw Failure.needsManualCheck("the list of package receipts could not be read")
        }
        guard known.split(separator: "\n").contains(Substring(packageIdentifier)) else { return }
        guard run("--forget", packageIdentifier) != nil else {
            throw Failure.needsManualCheck("the package receipt could not be removed")
        }
    }

    private static func run(_ arguments: String...) -> String? {
        let process = Process(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/pkgutil")
        process.arguments = arguments
        process.environment = [:]
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        guard (try? process.run()) != nil else { return nil }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return process.terminationStatus == 0 ? String(decoding: data, as: UTF8.self) : nil
    }

    /// Only a definite "no such file" counts.
    private func isAbsent(_ path: String) -> Bool {
        var info = stat()
        return lstat(path, &info) != 0 && errno == ENOENT
    }
}
