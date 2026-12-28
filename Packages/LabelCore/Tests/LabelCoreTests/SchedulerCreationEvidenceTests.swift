import XCTest
@testable import LabelCore

final class SchedulerCreationEvidenceTests: XCTestCase {
    private func acquisition(_ history: [(Int, String, String)]?) throws -> SchedulerQueueAcquisition {
        SchedulerCreationEvidence.acquisition(
            of: try PlannedSchedulerQueue(name: "Label_4x6"),
            events: history?.map { SchedulerQueueEvent(sequenceNumber: $0.0, keyword: $0.1, queueName: $0.2) })
    }

    func testOneAddedEventProvesCreation() throws {
        XCTAssertEqual(try acquisition([(1, "printer-added", "Label_4x6")]), .exclusiveCreation)
    }

    func testEventsForOtherQueuesDoNotMatter() throws {
        XCTAssertEqual(try acquisition([
            (1, "printer-modified", "Office"), (2, "printer-added", "Label_4x6"), (3, "printer-deleted", "Old"),
        ]), .exclusiveCreation)
    }

    /// Another administrator's queue appeared first, so ours modified it.
    func testAQueueThatAppearedFirstIsAmbiguous() throws {
        XCTAssertEqual(try acquisition([(1, "printer-added", "Label_4x6"), (2, "printer-modified", "Label_4x6")]),
                       .ambiguousCreateOrModify)
        XCTAssertEqual(try acquisition([(1, "printer-modified", "Label_4x6")]), .ambiguousCreateOrModify)
    }

    /// CUPS ignores case, so an event under another spelling is about this queue.
    func testAnotherSpellingIsTheSameQueue() throws {
        XCTAssertEqual(try acquisition([(1, "printer-added", "Label_4x6"), (2, "printer-modified", "LABEL_4X6")]),
                       .ambiguousCreateOrModify)
    }

    func testAnyOtherHistoryOfTheNameIsAmbiguous() throws {
        for (first, second) in [("printer-deleted", "printer-added"), ("printer-added", "printer-deleted"),
                                ("printer-added", "printer-added"), ("printer-added", "something-new")] {
            XCTAssertEqual(try acquisition([(1, first, "Label_4x6"), (2, second, "Label_4x6")]),
                           .ambiguousCreateOrModify, "\(first), \(second)")
        }
    }

    func testAnIncompleteOrUnreadableRecordIsAmbiguous() throws {
        XCTAssertEqual(try acquisition(nil), .ambiguousCreateOrModify)
        XCTAssertEqual(try acquisition([]), .ambiguousCreateOrModify)
        // Lost at the start, lost in the middle, and out of order.
        XCTAssertEqual(try acquisition([(2, "printer-added", "Label_4x6")]), .ambiguousCreateOrModify)
        XCTAssertEqual(try acquisition([(1, "printer-added", "Label_4x6"), (3, "printer-added", "Office")]),
                       .ambiguousCreateOrModify)
        XCTAssertEqual(try acquisition([(2, "printer-added", "Label_4x6"), (1, "printer-added", "Office")]),
                       .ambiguousCreateOrModify)
    }

    func testTheSubscriptionAsksForEveryEventTheRuleReads() {
        XCTAssertEqual(SchedulerCreationEvidence.requiredEventKeywords,
                       ["printer-added", "printer-modified", "printer-deleted"])
    }
}
