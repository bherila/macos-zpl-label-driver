import XCTest
@testable import LabelCore

final class FreshQueueNameTests: XCTestCase {
    func testKeepsThePrefixAndAdds32HexDigits() throws {
        let name = try FreshQueueName(prefix: "ZPL_Label").queue.name
        XCTAssertNotNil(name.range(of: "^ZPL_Label_[0-9a-f]{32}$", options: .regularExpression), name)
    }

    func testEveryNameIsDifferent() throws {
        let names = try (0..<1_000).map { _ in try FreshQueueName(prefix: "Label").queue.name }
        XCTAssertEqual(Set(names).count, names.count)
        // Every digit varies, so none of the 128 bits is a constant.
        for position in 6..<38 {
            XCTAssertGreaterThan(Set(names.map { Array($0)[position] }).count, 8, "position \(position)")
        }
    }

    func testOnlyItsOwnNameIsProvedCreated() throws {
        let fresh = try FreshQueueName(prefix: "Label")
        XCTAssertEqual(fresh.acquisition(of: fresh.queue), .exclusiveCreation)
        XCTAssertEqual(fresh.acquisition(of: try FreshQueueName(prefix: "Label").queue), .ambiguousCreateOrModify)
        XCTAssertEqual(fresh.acquisition(of: try PlannedSchedulerQueue(name: "Label")), .ambiguousCreateOrModify)
    }

    func testRefusesAPrefixThatIsNotAQueueName() {
        for prefix in ["", "-Label", "Label/4x6", "Label 4x6", String(repeating: "L", count: 95)] {
            XCTAssertThrowsError(try FreshQueueName(prefix: prefix), prefix)
        }
        XCTAssertNoThrow(try FreshQueueName(prefix: String(repeating: "L", count: 94)))
    }
}
