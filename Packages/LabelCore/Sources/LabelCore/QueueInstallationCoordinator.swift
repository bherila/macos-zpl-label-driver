import Foundation

/// One shared installation namespace. The claim is synchronous and covers
/// failures and automatic rollback as well as the successful path.
public protocol QueueInstallationLock {
    func withExclusiveAccess<T>(_ operation: () throws -> T) throws -> T
}

public enum QueueRemovalReadiness: Sendable {
    case idle, jobsOutstanding, unknown
}

/// A scheduler adapter must also refuse removal if a held or active job
/// arrives after this check. The installation lock only coordinates writers.
public protocol ManagedQueueInstallationSink: QueueInstallationEffectSink {
    mutating func removalReadiness(for queue: PlannedSchedulerQueue) -> QueueRemovalReadiness
}

public enum QueueCoordinationError: Error, Equatable {
    case receiptMismatch
    case jobsOutstanding
    case jobStateUnknown
    case installationFailed(QueueInstallationError, QueueInstallationOutcome)
}

/// Entry points for a future OS-authorized adapter. The lock confers no
/// permission to mutate files or a scheduler. No adapter is selected here.
public struct QueueInstallationCoordinator<Lock: QueueInstallationLock> {
    private let lock: Lock

    public init(lock: Lock) { self.lock = lock }

    public func install<Sink: QueueInstallationEffectSink>(
        _ intent: QueueInstallationIntent, using sink: inout Sink
    ) throws -> QueueInstallationOutcome {
        try lock.withExclusiveAccess {
            let state = QueueInstallationPreconditions.capture(for: intent, from: &sink)
            let plan = try QueueInstallationPlan(
                transactionID: QueueInstallationTransactionID(hex: Self.token()),
                queueIncarnation: SchedulerQueueIncarnation(token: Self.token() + Self.token()),
                intent: intent, preconditions: state)
            var transaction = try QueueInstallationTransaction(plan: plan)
            do {
                let staged = try transaction.stage(using: &sink)
                let validated = try transaction.validateStagedArtifacts(staged, using: &sink)
                try transaction.createQueue(authorizedBy: validated, using: &sink)
                return try transaction.complete(using: &sink)
            } catch {
                let reason = error as? QueueInstallationError ?? .effectFailed
                throw QueueCoordinationError.installationFailed(reason, transaction.rollBack(using: &sink))
            }
        }
    }

    /// The caller supplies the independently approved inventory and transaction,
    /// never a path or destination chosen by the receipt itself.
    public func recover<Sink: ManagedQueueInstallationSink>(
        _ expected: QueueInstallationIntent, transactionID: QueueInstallationTransactionID,
        authority: QueueInstallationRecoveryAuthority, using sink: inout Sink
    ) throws -> QueueInstallationOutcome {
        try lock.withExclusiveAccess {
            var recovery = try QueueInstallationRecovery.load(
                journalAt: expected.ownershipRecord, authority: authority, using: &sink)
            guard recovery.record.transactionID == transactionID, recovery.record.intent == expected else {
                throw QueueCoordinationError.receiptMismatch
            }
            if recovery.record.owns(.schedulerQueue) || recovery.record.pendingArtifact == .schedulerQueue {
                switch sink.observeQueue(expected.queue) {
                case .confirmedAbsent: break
                case .queryFailed: throw QueueCoordinationError.jobStateUnknown
                case .present:
                    switch sink.removalReadiness(for: expected.queue) {
                    case .idle: break
                    case .jobsOutstanding: throw QueueCoordinationError.jobsOutstanding
                    case .unknown: throw QueueCoordinationError.jobStateUnknown
                    }
                }
            }
            return recovery.recover(using: &sink)
        }
    }

    private static func token() -> String {
        UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    }
}
