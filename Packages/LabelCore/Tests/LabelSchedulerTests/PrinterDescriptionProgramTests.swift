import XCTest
@testable import LabelScheduler

final class PrinterDescriptionProgramTests: XCTestCase {
    private func path(_ text: String) -> String? {
        PrinterDescriptionProgram.path(in: Array(text.utf8))?.value
    }

    private let filter = "*cupsFilter: \"application/pdf 0 /opt/label/filter\"\n"
    private let filter2 = "*cupsFilter2: \"application/pdf application/vnd.cups-raw 0 /opt/label/filter\"\n"

    func testTheOneProgramIsFound() {
        XCTAssertEqual(path("*PPD-Adobe: \"4.3\"\n" + filter + "*NickName: \"filter\"\n"), "/opt/label/filter")
        XCTAssertEqual(path("*cupsVersion: 2.3\r\n" + filter2), "/opt/label/filter")
        // One program for two kinds of input is still one program.
        XCTAssertEqual(path(filter + filter2), "/opt/label/filter")
    }

    func testAnythingThatCouldRunSomethingElseIsNotAnswered() {
        XCTAssertNil(path("*PPD-Adobe: \"4.3\"\n"))
        for extra in ["*cupsFilter2: \"text/plain a/b 0 /other\"\n", "*CUPSFILTER: \"text/plain 0 /other\"\n",
                      "*cupsPreFilter: \"application/pdf 0 /other\"\n", "*cupsPortMonitor usb: \"/other\"\n",
                      "*cupsCommands: \"Clean\"\n", "*Include: \"/other.ppd\"\n"] {
            XCTAssertNil(path(filter + extra), extra)
            XCTAssertNil(path(extra + filter), extra)
        }
    }

    func testAnUnusableProgramIsNotAnswered() {
        for value in ["application/pdf 0 rastertolabel", "application/pdf 0 -", "application/pdf 0 /a/../b",
                      "application/pdf 0 /a b", "application/pdf /a", ""] {
            XCTAssertNil(path("*cupsFilter: \"\(value)\"\n"), value)
        }
        XCTAssertNil(path("*cupsFilter: \"application/pdf 0 /a\n"))
        XCTAssertNil(path("*cupsFilter2: \"application/pdf 0 /a\"\n"))
    }
}
