import CoreGraphics
import Foundation
import LabelCore
import XCTest
@testable import LabelMac

final class LetterProofTests: XCTestCase {
    private func document(letter: Bool) throws -> Data {
        let data = NSMutableData()
        let consumer = try XCTUnwrap(CGDataConsumer(data: data as CFMutableData))
        var box = CGRect(x: 0, y: 0, width: letter ? 612 : 288, height: letter ? 792 : 432)
        let context = try XCTUnwrap(CGContext(consumer: consumer, mediaBox: &box, nil))
        context.beginPDFPage(nil)
        context.setFillColor(gray: 0, alpha: 1)
        if letter {
            context.translateBy(x: 162, y: 180)
            for x: CGFloat in [0, 288] {
                for y: CGFloat in [0, 432] {
                    context.fill(CGRect(x: x == 0 ? -24 : 294, y: y, width: 18, height: 1))
                    context.fill(CGRect(x: x, y: y == 0 ? -24 : 438, width: 1, height: 18))
                }
            }
        }
        context.fill(CGRect(x: 8, y: 301, width: 144, height: 89))
        context.fill(CGRect(x: 257, y: 15, width: 27, height: 20))
        context.endPDFPage()
        context.closePDF()
        return data as Data
    }

    private func extract(_ pdf: Data, letter: Bool) throws -> MonochromeBitmap {
        let stock = PhysicalSize(width: try Millimeters(101.6), height: try Millimeters(152.4))
        let canvas = try DotCanvas(physicalSize: stock, resolution: DotResolution(
            xDotsPerMillimeter: 8, yDotsPerMillimeter: 8))
        let box = try PDFPageBox(originX: 0, originY: 0, width: letter ? 612 : 288, height: letter ? 792 : 432)
        let trim = try letter
            ? NormalizedRect(x: 162 / 612, y: 180 / 792, width: 288 / 612, height: 432 / 792)
            : NormalizedRect(x: 0, y: 0, width: 1, height: 1)
        let rule = try WorkflowPageRule(sourcePage: 1,
                expectedInput: ExpectedInputPage(uprightPhysicalSize: box.effectivePhysicalSize()),
                disposition: .extract([try ExtractionRegion(id: "trim", normalizedRect: trim,
                                                            outputOrder: 0)]))
        let profile = try WorkflowProfile(id: "trim", revision: 1, outputStockID: "4x6",
                                          outputStock: stock, pageRules: [rule])
        let plan = try ExtractionPlanner.plan(sourcePages: [box], profile: profile)
        let label = try XCTUnwrap(plan.outputLabels.first)
        return try QuartzPlannedExtraction.prepare(originalPDF: pdf, label: label, canvas: canvas,
            conversion: .textAndBarcodeThreshold(cutoff: 128)).bitmap
    }

    func testCenteredLetterTrimExcludesMarksAndMatchesNativeStockAtEightDotsPerMillimeter() throws {
        let native = try extract(document(letter: false), letter: false)
        let proof = try extract(document(letter: true), letter: true)
        XCTAssertEqual(native.layout.width, 813)
        XCTAssertEqual(native.layout.height, 1219)
        XCTAssertTrue(native.bytes.contains(0xff))
        XCTAssertTrue(proof.bytes == native.bytes)
    }
}
