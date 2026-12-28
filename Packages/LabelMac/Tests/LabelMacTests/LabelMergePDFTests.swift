import Foundation
import LabelCore
import XCTest
@testable import LabelMac

/// PDFs drawn by LabelMerge's own code (Fixtures/labelmerge/manifest.json) through document opening,
/// the editor model, the supervised render worker and the packed bitmap. No printer or queue.
@MainActor
final class LabelMergePDFTests: XCTestCase {
    func testThermalLabelsOpenAssistedAtTheirNativeSize() async throws {
        let editor = try await open("thermal-4x6", mode: .assisted)
        XCTAssertEqual(editor.profile.id, "native-4x6-local")
        XCTAssertEqual(editor.regions.map(\.sourcePage), [1, 2])
        for rule in editor.profile.pageRules {
            XCTAssertEqual(rule.expectedInput.uprightPhysicalSize.width.value, 101.6, accuracy: 1e-6)
            XCTAssertEqual(rule.expectedInput.uprightPhysicalSize.height.value, 152.4, accuracy: 1e-6)
        }
        // Poppler drew the same pages at 203.2 dpi with ink from x 19 and 17, y 30 and 28 and to
        // y 367 and 311. Helvetica differs by renderer, so allow a few dots, not a shifted label.
        for (region, expected) in zip(editor.regions, [(19, 30, 766, 367), (17, 28, 775, 311)]) {
            let bitmap = try await preview(editor, region.id)
            XCTAssertEqual([bitmap.layout.width, bitmap.layout.height], [813, 1_219])
            let ink = try XCTUnwrap(inkBounds(bitmap))
            for (actual, wanted) in [(ink.0, expected.0), (ink.1, expected.1), (ink.2, expected.2), (ink.3, expected.3)] {
                XCTAssertLessThanOrEqual(abs(actual - wanted), 6)
            }
        }
    }

    func testLetterProofTrimExcludesCutMarksAndMatchesTheNativeLabel() async throws {
        // The proof has no label border, only cut marks. Assisted opening must say so rather than
        // choose a crop from them.
        let refused = try openingModel()
        refused.open(fixture("letter-proof-4x6"))
        await refused.currentOpeningTask?.value
        XCTAssertNil(refused.editor)
        XCTAssertEqual(refused.error, "No label border found. A manual extraction workflow is required.")

        let native = try await open("thermal-4x6", mode: .assisted)
        let proof = try await open("letter-proof-4x6", mode: .manual)
        XCTAssertTrue(proof.isManualDraft)
        XCTAssertEqual(proof.regions.map(\.sourcePage), [1, 2])
        var labels: [MonochromeBitmap] = []
        for page in 0..<2 {
            proof.select(proof.regions[page].id)
            // Typed in the order the editor accepts: the starting region fills the sheet, so its
            // size must shrink before its corner can move.
            try enter(proof, width: 101.6)
            try enter(proof, height: 152.4)
            try enter(proof, left: 57.15)
            try enter(proof, top: 63.5)
            let trimmed = try await preview(proof, proof.regions[page].id)
            let expected = try await preview(native, native.regions[page].id)
            XCTAssertEqual([trimmed.layout.width, trimmed.layout.height], [813, 1_219])
            // Millimetres divided by the page size differ from the exact quotient in the last bit. That
            // moved 19 dots on the edges of page 1's letters across the threshold, and none on page 2.
            XCTAssertEqual(dotsOutOfPlace(trimmed, expected), 0, "page \(page + 1)")
            XCTAssertLessThan(differingDots(trimmed, expected), 100, "page \(page + 1)")
            labels.append(trimmed)

            // Review and saving accept exactly this preview.
            XCTAssertTrue(proof.canConfirmSelectedBoundsAndPreview)
            try proof.confirmSelectedBoundsAndPreviewReviewed(expectedProfile: proof.profile,
                expectedPreview: proof.preview, expectedEditGeneration: proof.editGeneration)
        }
        XCTAssertNotEqual(labels[0], labels[1])
        XCTAssertEqual(proof.unreviewedRegionCount, 1, "Editing page 2 withdraws the review of page 1")

        // The marks are on the page: a crop 5 mm larger on every side contains ink beyond the trim.
        proof.select(proof.regions[0].id)
        try proof.setSelectedRegionMillimeters(left: 52.15, top: 58.5, width: 111.6, height: 162.4)
        let marked = try await preview(proof, proof.regions[0].id)
        XCTAssertGreaterThan(try XCTUnwrap(inkBounds(marked)).3, 1_150)
        XCTAssertLessThan(try XCTUnwrap(inkBounds(labels[0])).3, 400)
        try proof.save()
        XCTAssertTrue(proof.isSaved)
    }

    func testEveryAverySheetLabelMatchesTheSameLabelOnItsOwnPage() async throws {
        let sheet = try await open("avery-5164", mode: .manual)
        let single = try await open("avery-5164-one-up", mode: .manual)
        let stock = PhysicalSize(width: try .inches(4), height: try Millimeters(25.4 * 10 / 3))
        for editor in [sheet, single] { try editor.setOutputStock(id: "custom-stock", size: stock) }
        XCTAssertEqual(single.regions.count, 6)

        // Left to right, then down: LabelMerge's order, in points from the sheet's top-left corner.
        let corners: [(Double, Double)] = [(11.25, 36), (312.75, 36), (11.25, 276), (312.75, 276), (11.25, 516), (312.75, 516)]
        for (index, corner) in corners.enumerated() {
            if index > 0 { try sheet.addRegionOnSelectedPage() }
            // Whole bounds, as drawing on the page or a saved revision supplies them.
            try sheet.setSelectedRegionMillimeters(left: corner.0 * 25.4 / 72, top: corner.1 * 25.4 / 72,
                                                   width: stock.width.value, height: stock.height.value)
        }
        XCTAssertEqual(sheet.regions.map(\.sourcePage), Array(repeating: 1, count: 6))
        XCTAssertEqual(sheet.regions.map(\.outputOrder), Array(0..<6))

        var seen: [MonochromeBitmap] = []
        for index in 0..<6 {
            let extracted = try await preview(sheet, sheet.regions[index].id)
            let expected = try await preview(single, single.regions[index].id)
            XCTAssertEqual([extracted.layout.width, extracted.layout.height], [813, 677])
            XCTAssertEqual(dotsOutOfPlace(extracted, expected), 0, "label \(index + 1)")
            XCTAssertLessThan(differingDots(extracted, expected), 100, "label \(index + 1)")
            XCTAssertFalse(seen.contains(extracted), "label \(index + 1) repeats another")
            seen.append(extracted)
        }
    }

    func testDotPictureKeepsEveryBarAndItsLetterProofMatches() async throws {
        let native = try await open("image-4x6", mode: .assisted)
        let label = try await preview(native, native.regions[0].id)
        let proof = try await open("image-letter-proof-4x6", mode: .manual)
        try proof.setSelectedRegionMillimeters(left: 57.15, top: 63.5, width: 101.6, height: 152.4)
        let trimmed = try await preview(proof, proof.regions[0].id)
        XCTAssertEqual(differingDots(trimmed, label), 0)

        // LabelMerge draws 812 dots across; this canvas has 813. Bars of 1 to 4 dots must all
        // survive the resampling and none may merge.
        let source = (0..<38).flatMap { _ in [1, 2, 3, 4] }
        let bars = runs(label, row: 400)
        XCTAssertEqual(bars.count, source.count)
        for (bar, expected) in zip(bars, source) { XCTAssertLessThanOrEqual(abs(bar.count - expected), 1) }
    }

    // MARK: -

    private func enter(_ editor: WorkflowEditorModel, left: Double? = nil, top: Double? = nil,
                       width: Double? = nil, height: Double? = nil) throws {
        let region = try XCTUnwrap(editor.regions.first { $0.id == editor.selectedRegionID })
        let page = try XCTUnwrap(editor.profile.pageRules.first { $0.sourcePage == region.sourcePage })
            .expectedInput.uprightPhysicalSize
        let rect = region.normalizedRect
        try editor.setSelectedRegionMillimeters(
            left: left ?? rect.x * page.width.value, top: top ?? rect.y * page.height.value,
            width: width ?? rect.width * page.width.value, height: height ?? rect.height * page.height.value,
            expectedBinding: WorkflowEditorEditBinding(regionID: region.id, editGeneration: editor.editGeneration))
    }

    /// The product's worker preview, which must equal the in-process renderer dot for dot.
    private func preview(_ editor: WorkflowEditorModel, _ region: String) async throws -> MonochromeBitmap {
        editor.select(region)
        await editor.refreshPreviewInWorker(workerExecutable: try worker())
        XCTAssertNil(editor.lastError)
        let prepared = try XCTUnwrap(editor.preview)
        XCTAssertEqual(prepared.regionID, region)
        try editor.refreshPreview()
        XCTAssertEqual(editor.preview, prepared)
        return prepared.bitmap
    }

    /// Left, top, right and bottom of the black dots; right and bottom are exclusive.
    private func inkBounds(_ bitmap: MonochromeBitmap) -> (Int, Int, Int, Int)? {
        let image = bitmap.grayscalePreview()
        var bounds: (Int, Int, Int, Int)?
        for y in 0..<image.height {
            for x in 0..<image.width where image.pixels[y * image.width + x] == 0 {
                let b = bounds ?? (x, y, x + 1, y + 1)
                bounds = (min(b.0, x), b.1, max(b.2, x + 1), y + 1)
            }
        }
        return bounds
    }

    private func runs(_ bitmap: MonochromeBitmap, row: Int) -> [Range<Int>] {
        let image = bitmap.grayscalePreview()
        var result: [Range<Int>] = [], start: Int?
        for x in 0...image.width {
            let black = x < image.width && image.pixels[row * image.width + x] == 0
            if black, start == nil { start = x }
            if !black, let from = start { result.append(from..<x); start = nil }
        }
        return result
    }

    private func differingDots(_ lhs: MonochromeBitmap, _ rhs: MonochromeBitmap) -> Int {
        guard lhs.layout == rhs.layout else { return .max }
        return zip(lhs.bytes, rhs.bytes).reduce(0) { $0 + ($1.0 ^ $1.1).nonzeroBitCount }
    }

    /// Dots of one colour in one bitmap with none of that colour on or beside them in the other.
    private func dotsOutOfPlace(_ lhs: MonochromeBitmap, _ rhs: MonochromeBitmap) -> Int {
        guard lhs.layout == rhs.layout else { return .max }
        let a = lhs.grayscalePreview(), b = rhs.grayscalePreview()
        func missing(_ value: UInt8, at index: Int, from other: [UInt8]) -> Bool {
            let x = index % a.width, y = index / a.width
            for row in max(0, y - 1)...min(a.height - 1, y + 1) {
                for column in max(0, x - 1)...min(a.width - 1, x + 1) where other[row * a.width + column] == value { return false }
            }
            return true
        }
        return a.pixels.indices.reduce(0) { count, index in
            guard a.pixels[index] != b.pixels[index] else { return count }
            return count + (missing(a.pixels[index], at: index, from: b.pixels) || missing(b.pixels[index], at: index, from: a.pixels) ? 1 : 0)
        }
    }

    private func open(_ name: String, mode: WorkflowOpeningMode) async throws -> WorkflowEditorModel {
        let model = try openingModel()
        model.open(fixture(name), mode: mode)
        await model.currentOpeningTask?.value
        XCTAssertNil(model.error)
        return try XCTUnwrap(model.editor)
    }

    private func openingModel() throws -> WorkflowDocumentOpeningModel {
        let url = FileManager.default.temporaryDirectory.appending(path: "LabelMergePDFTests-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return WorkflowDocumentOpeningModel(store: try WorkflowProfileStore(root: url), workerExecutable: try worker())
    }

    private var root: URL {
        var value = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { value.deleteLastPathComponent() }
        return value
    }

    private func fixture(_ name: String) -> URL { root.appending(path: "Fixtures/labelmerge/\(name).pdf") }

    private func worker() throws -> URL {
        #if DEBUG
        let configuration = "debug"
        #else
        let configuration = "release"
        #endif
        let url = root.appending(path: "Packages/LabelMac/.build/\(configuration)/label-render-worker")
        return try XCTUnwrap(FileManager.default.isExecutableFile(atPath: url.path) ? url : nil)
    }
}
