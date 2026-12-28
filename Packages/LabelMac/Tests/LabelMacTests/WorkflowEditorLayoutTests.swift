import AppKit
import SwiftUI
import XCTest
@testable import LabelMac

@MainActor
final class WorkflowEditorLayoutTests: XCTestCase {
    func testEditorHasFiniteUsefulHeightInsideVerticalSetupScroll() throws {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { root.deleteLastPathComponent() }
        let source = try Data(contentsOf: root.appending(path: "Fixtures/generated/letter-one.pdf"))
        let scratch = FileManager.default.temporaryDirectory.appending(path: "editor-layout-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: scratch) }
        let model = try WorkflowEditorBootstrap.makeModel(originalPDF: source,
            store: WorkflowProfileStore(root: scratch))
        // Vertical scrolling proposes unbounded height to its children. The
        // editor must reserve its own space instead of drawing over siblings.
        func split(_ view: NSView) -> NSSplitView? {
            if let pane = view as? NSSplitView { return pane }
            return view.subviews.lazy.compactMap { split($0) }.first
        }
        let editor = NSHostingView(rootView: ScrollView { WorkflowEditorView(model: model) })
        for width: CGFloat in [820, 1200, 900, 820] {
            editor.frame = NSRect(x: 0, y: 0, width: width, height: 760)
            editor.layoutSubtreeIfNeeded()
            let panes = try XCTUnwrap(split(editor)).arrangedSubviews
            guard panes.count == 2 else { return XCTFail("Expected both editor panes") }
            XCTAssertGreaterThanOrEqual(panes[0].frame.width, 180)
            XCTAssertGreaterThanOrEqual(panes[1].frame.width, 480)
            XCTAssertLessThanOrEqual(panes[0].frame.maxX, panes[1].frame.minX)
        }
        for width: CGFloat in [820, 900, 1200] {
            let host = NSHostingView(rootView: WorkflowEditorView(model: model).frame(width: width))
            host.frame = NSRect(x: 0, y: 0, width: width, height: 760)
            host.layoutSubtreeIfNeeded()
            let height = host.fittingSize.height
            XCTAssertTrue(height.isFinite)
            XCTAssertGreaterThanOrEqual(height, 500, "Native split view must reserve usable editor space")
            XCTAssertLessThanOrEqual(height, 900, "Details must scroll within the editor, not expand its allocation")
        }
    }
}
