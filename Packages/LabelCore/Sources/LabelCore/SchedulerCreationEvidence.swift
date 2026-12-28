/// One queue event read back from a scheduler subscription.
///
/// CUPS numbers a subscription's events from 1 and handles requests one at a
/// time, so these are the scheduler's own account of what happened, in order.
public struct SchedulerQueueEvent: Equatable, Sendable {
    public let sequenceNumber: Int
    /// The IPP `notify-subscribed-event` keyword, as received.
    public let keyword: String
    public let queueName: String

    public init(sequenceNumber: Int, keyword: String, queueName: String) {
        self.sequenceNumber = sequenceNumber
        self.keyword = keyword
        self.queueName = queueName
    }
}

/// Decides whether a create request proved that it created the queue.
///
/// Adding a queue is create-or-modify, and its success response is the same
/// either way. The scheduler does distinguish the two when it reports events:
/// it sends `printer-added` for a new name and `printer-modified` for one that
/// already existed. A subscription opened before the request therefore shows
/// whether another administrator got there first.
///
/// This only judges events. It opens no connection and changes no queue.
public enum SchedulerCreationEvidence {
    /// The events a subscription must ask for. Leaving one out would hide the
    /// very history this judges.
    public static let requiredEventKeywords = ["printer-added", "printer-modified", "printer-deleted"]

    /// `exclusiveCreation` only when the complete record shows this name being
    /// added once and nothing else happening to it.
    ///
    /// - Parameter events: every event since the subscription was opened, or nil
    ///   if they could not be read. The caller opens the subscription before it
    ///   sends the create request, and reads it after the request returns.
    public static func acquisition(
        of queue: PlannedSchedulerQueue, events: [SchedulerQueueEvent]?
    ) -> SchedulerQueueAcquisition {
        guard let events,
              // The scheduler discards old events once its limit is reached. A
              // record that does not start at 1, or skips a number, has lost
              // some, and one of those may have been about this queue.
              events.map(\.sequenceNumber) == Array(1..<(events.count + 1)) else {
            return .ambiguousCreateOrModify
        }
        // CUPS looks destinations up without regard to case.
        let name = queue.name.lowercased()
        let history = events.filter { $0.queueName.lowercased() == name }.map(\.keyword)
        return history == ["printer-added"] ? .exclusiveCreation : .ambiguousCreateOrModify
    }
}
