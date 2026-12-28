/// A queue name made for one installation, which no other queue can have.
///
/// Adding a queue is create-or-modify, its success response is the same either
/// way, and Apple's scheduler offers no events that tell the two apart (ADR
/// 0005 B1). A name containing 128 random bits settles it beforehand: there was
/// no queue of that name to modify, so a successful request created one.
///
/// The bits are always generated here, never supplied, so holding one of these
/// is the proof. This opens no connection and changes no queue.
public struct FreshQueueName: Equatable, Sendable {
    public let queue: PlannedSchedulerQueue

    /// - Parameter prefix: the readable part, for people using `lpstat`. The
    ///   print dialog shows the queue's description instead.
    public init(prefix: String) throws {
        let digits = (0..<32).map { _ in String(Int.random(in: 0..<16), radix: 16) }.joined()
        queue = try PlannedSchedulerQueue(name: "\(prefix)_\(digits)")
    }

    /// What a *successful* create request for `queue` proved. Only a request
    /// for this very name proves anything.
    public func acquisition(of queue: PlannedSchedulerQueue) -> SchedulerQueueAcquisition {
        queue == self.queue ? .exclusiveCreation : .ambiguousCreateOrModify
    }
}
