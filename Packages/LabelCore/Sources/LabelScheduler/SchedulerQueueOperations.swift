import CUPSSchedulerBridge
import Foundation
import LabelCore

/// The scheduler half of the installation effect sink: reads, creates and
/// removes the one queue an intent plans, and touches no other.
///
/// **It can only create a queue that discards its jobs.** A USB destination is
/// refused before anything runs, because how the device address is written
/// without a serial number is still unproven (DECISIONS D24). The new queue is
/// also left stopped and rejecting jobs.
///
/// Use only within the installation claim. That covers cooperating processes; an
/// administrator can still change the queue between the last check and a removal
/// (ADR 0005 B1).
public struct SchedulerQueueOperations {
    public enum ConfigurationError: Error, Equatable {
        case invalidDisplayName
        /// The intent's queue was not named by the `FreshQueueName` supplied.
        case queueNameNotFresh
    }

    static let discardURI = "file:///dev/null"
    /// Stored as the queue's default for an option nothing else uses.
    static let tokenOption = "labeldriver-install-default"
    static let maximumDescriptionBytes = 1 << 20
    static let maximumFilterBytes = 256 << 20

    private let intent: QueueInstallationIntent
    private let name: FreshQueueName?
    private let displayName: String
    private let sha256: ([UInt8]) -> String
    private let command: SchedulerCommand
    private let socketOwner: UInt32

    /// To install. `name` must be the one that named the intent's queue.
    ///
    /// - Parameters:
    ///   - displayName: what the print dialog shows for the queue.
    ///   - sha256: the lowercase hex digest of some bytes. `LabelCore` has none.
    public init(
        installing intent: QueueInstallationIntent, named name: FreshQueueName, displayName: String,
        sha256: @escaping ([UInt8]) -> String
    ) throws {
        try self.init(intent: intent, name: name, displayName: displayName, sha256: sha256,
                      socketPath: Self.systemSocketPath, socketOwner: 0)
    }

    /// To check or remove what an earlier run installed. Creating is refused.
    public init(managing intent: QueueInstallationIntent, sha256: @escaping ([UInt8]) -> String) throws {
        try self.init(intent: intent, name: nil, displayName: "-", sha256: sha256,
                      socketPath: Self.systemSocketPath, socketOwner: 0)
    }

    // A test runs the identical code against a private scheduler.
    init(
        intent: QueueInstallationIntent, name: FreshQueueName?, displayName: String,
        sha256: @escaping ([UInt8]) -> String, socketPath: String, socketOwner: UInt32
    ) throws {
        guard (1...127).contains(displayName.utf8.count),
              displayName.unicodeScalars.allSatisfy({ $0.value >= 0x20 && $0.value < 0x7f })
        else { throw ConfigurationError.invalidDisplayName }
        if let name, name.queue != intent.queue { throw ConfigurationError.queueNameNotFresh }
        self.intent = intent
        self.name = name
        self.displayName = displayName
        self.sha256 = sha256
        command = SchedulerCommand(socketPath: socketPath)
        self.socketOwner = socketOwner
    }

    #if os(macOS)
    static let systemSocketPath = "/private/var/run/cupsd"
    #else
    static let systemSocketPath = "/run/cups/cups.sock"
    #endif

    // MARK: - Reading

    public func observeQueue(_ queue: PlannedSchedulerQueue) -> SchedulerQueueObservation {
        let state: label_scheduler_queue_state
        switch read(queue) {
        case .failed: return .queryFailed
        case .absent: return .confirmedAbsent
        case let .present(reported): state = reported
        }
        let description = readDescription(queue)
        return .present(SchedulerQueueState(
            incarnation: try? SchedulerQueueIncarnation(token: text(state.token)),
            destination: text(state.device_uri) == Self.discardURI ? .known(.inertDiscardSink) : .unknown,
            // The scheduler keeps a copy, so its bytes are what can be read back.
            // They are reported under the planned path because nothing else is.
            printerDescription: description
                .flatMap { try? SchedulerQueueDescriptionIdentity(
                    path: intent.printerDescription.path, contentSHA256: sha256($0)) }
                .map { .known($0) } ?? .unknown,
            invokedFilter: description.flatMap(filterBinding).map { .known($0) } ?? .unknown))
    }

    public func removalReadiness(for queue: PlannedSchedulerQueue) -> QueueRemovalReadiness {
        switch read(queue) {
        case .absent: return .idle
        case let .present(state) where state.outstanding_jobs >= 0:
            return state.outstanding_jobs == 0 ? .idle : .jobsOutstanding
        case .present, .failed: return .unknown
        }
    }

    private enum Reading {
        case present(label_scheduler_queue_state)
        /// The scheduler itself said there is no such queue.
        case absent
        case failed
    }

    private func read(_ queue: PlannedSchedulerQueue) -> Reading {
        guard socketIsTrusted() else { return .failed }
        var state = label_scheduler_queue_state()
        switch label_scheduler_read_queue(command.socketPath, queue.name, Self.tokenOption, &state) {
        case 1: return .present(state)
        case 0: return .absent
        default: return .failed
        }
    }

    private func socketIsTrusted() -> Bool {
        var info = stat()
        return lstat(command.socketPath, &info) == 0 && info.st_mode & S_IFMT == S_IFSOCK
            && info.st_uid == socketOwner
    }

    private func readDescription(_ queue: PlannedSchedulerQueue) -> [UInt8]? {
        guard let file = tmpfile() else { return nil }
        defer { fclose(file) }
        let descriptor = fileno(file)
        guard label_scheduler_read_description(command.socketPath, queue.name, descriptor) == 1,
              lseek(descriptor, 0, SEEK_SET) == 0 else { return nil }
        return Self.contents(of: descriptor, limit: Self.maximumDescriptionBytes)
    }

    private func filterBinding(in description: [UInt8]) -> PrinterDescriptionFilterBinding? {
        guard let path = PrinterDescriptionProgram.path(in: description) else { return nil }
        let descriptor = open(path.value, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
        guard descriptor >= 0 else { return nil }
        defer { close(descriptor) }
        return Self.contents(of: descriptor, limit: Self.maximumFilterBytes)
            .flatMap { try? PrinterDescriptionFilterBinding(filterPath: path, filterSHA256: sha256($0)) }
    }

    private static func contents(of descriptor: Int32, limit: Int) -> [UInt8]? {
        var info = stat()
        guard fstat(descriptor, &info) == 0, info.st_mode & S_IFMT == S_IFREG, info.st_size <= limit,
              let data = try? FileHandle(fileDescriptor: descriptor, closeOnDealloc: false)
                .read(upToCount: limit + 1), data.count <= limit else { return nil }
        return [UInt8](data)
    }

    private func text<T>(_ buffer: T) -> String {
        withUnsafeBytes(of: buffer) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    }

    // MARK: - Changing

    /// Throws only when no queue was made. Any other doubt is returned as
    /// `ambiguousCreateOrModify`, which the transaction never completes on.
    public func createQueue(
        _ queue: PlannedSchedulerQueue, describedBy description: PlannedFileArtifact,
        deliveringTo destination: QueueDestination, incarnation: SchedulerQueueIncarnation
    ) throws -> SchedulerQueueAcquisition {
        guard let name, queue == intent.queue, description == intent.printerDescription else {
            throw QueueInstallationError.preconditionsIntentMismatch
        }
        guard destination == .inertDiscardSink, intent.destination == destination else {
            throw QueueInstallationError.invalidDestination
        }
        guard observeQueue(queue) == .confirmedAbsent else { throw QueueInstallationError.effectFailed }
        // One request carries all of it, so there is no moment at which the
        // queue exists without its token.
        switch command.run("lpadmin", [
            "-p", queue.name, "-D", displayName, "-v", Self.discardURI, "-P", description.path.value,
            "-o", "printer-is-shared=false", "-o", "\(Self.tokenOption)=\(incarnation.token)",
        ]) {
        case .succeeded: return name.acquisition(of: queue)
        case .notStarted: throw QueueInstallationError.effectFailed
        case .interrupted: return .ambiguousCreateOrModify
        case .refused:
            guard observeQueue(queue) == .confirmedAbsent else { return .ambiguousCreateOrModify }
            throw QueueInstallationError.effectFailed
        }
    }

    /// Stops new jobs, then deletes the queue if it is still exactly the one
    /// described and has none left. Throws when it left the queue as it was.
    public func removeQueue(
        _ queue: PlannedSchedulerQueue, ifIncarnationMatches incarnation: SchedulerQueueIncarnation,
        andDestinationMatches destination: QueueDestination,
        andDescriptionMatches description: SchedulerQueueDescriptionIdentity,
        andFilterBindingMatches filter: PrinterDescriptionFilterBinding
    ) throws -> SchedulerQueueRemoval {
        func difference() -> SchedulerQueueRemoval? {
            guard case let .present(state) = observeQueue(queue) else { return .unknown }
            if state.incarnation != incarnation { return .incarnationChanged }
            if state.destination != .known(destination) { return .destinationChanged }
            if state.printerDescription != .known(description) { return .descriptionChanged }
            if state.invokedFilter != .known(filter) { return .filterBindingChanged }
            return nil
        }
        if let difference = difference() { return difference }
        guard case let .present(before) = read(queue), before.accepting_jobs >= 0 else {
            throw QueueInstallationError.effectFailed
        }
        if before.accepting_jobs == 1, command.run("cupsreject", [queue.name]) != .succeeded {
            return .unknown
        }
        // Checked after the queue stopped accepting, so no job can arrive unseen.
        let isIdle = removalReadiness(for: queue) == .idle
        let changed = difference()
        guard isIdle, changed == nil else {
            if before.accepting_jobs == 1, command.run("cupsaccept", [queue.name]) != .succeeded {
                return .unknown
            }
            if let changed { return changed }
            throw QueueInstallationError.effectFailed
        }
        _ = command.run("lpadmin", ["-x", queue.name])
        return observeQueue(queue) == .confirmedAbsent ? .removed : .unknown
    }
}
