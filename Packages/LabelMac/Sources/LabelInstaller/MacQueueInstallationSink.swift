import Foundation
import LabelCore
import LabelScheduler

/// What `QueueInstallationCoordinator` drives on a Mac: files in one protected
/// folder and one queue. It can install only a queue that discards its jobs;
/// see `SchedulerQueueOperations`.
public struct MacQueueInstallationSink: ManagedQueueInstallationSink {
    private let files: QueueInstallationFiles
    private let scheduler: SchedulerQueueOperations

    /// To install. `name` must be the one that named the intent's queue.
    public init(
        installing intent: QueueInstallationIntent, named name: FreshQueueName, displayName: String,
        filter: Data, printerDescription: Data
    ) throws {
        files = try QueueInstallationFiles(intent: intent, payload: (filter, printerDescription))
        scheduler = try SchedulerQueueOperations(
            installing: intent, named: name, displayName: displayName, sha256: QueueInstallationFiles.digest)
    }

    /// To check or remove what an earlier run installed.
    public init(managing intent: QueueInstallationIntent) throws {
        files = try QueueInstallationFiles(intent: intent, payload: nil)
        scheduler = try SchedulerQueueOperations(managing: intent, sha256: QueueInstallationFiles.digest)
    }

    public func observeQueue(_ queue: PlannedSchedulerQueue) -> SchedulerQueueObservation {
        scheduler.observeQueue(queue)
    }

    public func removalReadiness(for queue: PlannedSchedulerQueue) -> QueueRemovalReadiness {
        scheduler.removalReadiness(for: queue)
    }

    public func createQueue(
        _ queue: PlannedSchedulerQueue, describedBy description: PlannedFileArtifact,
        deliveringTo destination: QueueDestination, incarnation: SchedulerQueueIncarnation
    ) throws -> SchedulerQueueAcquisition {
        try scheduler.createQueue(queue, describedBy: description, deliveringTo: destination, incarnation: incarnation)
    }

    public func removeQueue(
        _ queue: PlannedSchedulerQueue, ifIncarnationMatches incarnation: SchedulerQueueIncarnation,
        andDestinationMatches destination: QueueDestination,
        andDescriptionMatches description: SchedulerQueueDescriptionIdentity,
        andFilterBindingMatches filter: PrinterDescriptionFilterBinding
    ) throws -> SchedulerQueueRemoval {
        try scheduler.removeQueue(
            queue, ifIncarnationMatches: incarnation, andDestinationMatches: destination,
            andDescriptionMatches: description, andFilterBindingMatches: filter)
    }

    public func observeFile(at path: AbsolutePath) -> FileArtifactObservation { files.observeFile(at: path) }

    public func createProtectedRoot(
        _ artifact: PlannedFileArtifact, inside parent: AbsolutePath,
        ifParentIdentityMatches identity: DirectoryIdentity
    ) throws -> ProtectedRootReservation {
        try files.createProtectedRoot(artifact, inside: parent, ifParentIdentityMatches: identity)
    }

    public func createFile(_ artifact: PlannedFileArtifact) throws -> FileArtifactCreation {
        try files.createFile(artifact)
    }

    public func persistOwnershipRecord(
        _ text: String, replacing previous: String?, at artifact: PlannedFileArtifact
    ) throws -> JournalDurability {
        try files.persistOwnershipRecord(text, replacing: previous, at: artifact)
    }

    public func readOwnershipRecord(
        at artifact: PlannedFileArtifact, maximumByteCount: Int
    ) -> OwnershipRecordObservation {
        files.readOwnershipRecord(at: artifact, maximumByteCount: maximumByteCount)
    }

    public func removeFile(_ artifact: PlannedFileArtifact) throws -> FileArtifactRemoval {
        try files.removeFile(artifact)
    }

    public func removeEmptyDirectory(_ artifact: PlannedFileArtifact) throws -> FileArtifactRemoval {
        try files.removeEmptyDirectory(artifact)
    }

    public func removeProtectedRootWithJournal(
        _ root: PlannedFileArtifact, journal: PlannedFileArtifact, ifJournalContentsMatch contents: String
    ) throws -> FileArtifactRemoval {
        try files.removeProtectedRootWithJournal(root, journal: journal, ifJournalContentsMatch: contents)
    }
}
