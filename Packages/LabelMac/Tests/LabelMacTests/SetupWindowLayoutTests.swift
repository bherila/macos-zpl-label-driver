import AppKit
import SwiftUI
import XCTest
@testable import LabelMac
@testable import LabelSetupApp

/// Issue #119: the editor's columns were seen overlapping, or not painted, for a moment after a window
/// or a PDF opened. This opens the app's root view in real `WindowGroup` windows and checks every
/// run-loop commit, because a check after layout settles cannot see a first pass that corrects itself.
/// It covers what this process commits, not what a display showed or how an open panel closing affects it.
@MainActor
final class SetupWindowLayoutTests: XCTestCase {
    func testEveryCommitThatContainsTheEditorHasItsSettledLayout() throws {
        let controller = try makeController()
        let documents = try XCTUnwrap(controller.documents)
        let scene = NSHostingSceneRepresentation {
            WindowGroup("Layout test", id: "setup-layout-test") { SetupRootView(controller: controller) }
        }
        NSApplication.shared.addSceneRepresentation(scene)
        let recorder = CommitRecorder()
        defer { recorder.stop() }

        let first = try openWindow(scene)
        defer { first.close() }
        first.setContentSize(NSSize(width: 820, height: 760))
        pump(0.3)
        XCTAssertTrue(recorder.take().isEmpty, "The editor exists only after a PDF opens")
        scrollToEnd(first) // The Open buttons are at the end of the page.

        documents.open(fixture("letter-one"), mode: .manual)
        XCTAssertTrue(pump(20) { documents.editor != nil })
        pump(0.4)
        try check(recorder.take(), "first window, first PDF", painted: true)

        let previous = documents.editor
        documents.open(fixture("a4-one"), mode: .manual)
        XCTAssertTrue(pump(20) { documents.editor !== previous })
        pump(0.4)
        try check(recorder.take(), "first window, second PDF", painted: true)

        recorder.ignored = first
        let second = try openWindow(scene)
        defer { second.close() }
        pump(0.4)
        // Its editor starts below the visible part of the page, where the list has made no rows yet.
        try check(recorder.take(), "second window", painted: false)

        for width: CGFloat in [820, 1_000, 900] {
            second.setContentSize(NSSize(width: width, height: 760))
            pump(0.2)
        }
        let resized = recorder.take()
        XCTAssertGreaterThan(Set(resized.map(\.split.width)).count, 1)
        XCTAssertEqual(resized.flatMap(\.problems), [])
    }

    private func check(_ commits: [Commit], _ step: String, painted: Bool) throws {
        let settled = try XCTUnwrap(commits.last, step)
        XCTAssertEqual(commits.flatMap(\.problems), [], step)
        XCTAssertEqual(commits.filter { $0.split != settled.split || $0.panes != settled.panes }, [], step)
        if painted {
            XCTAssertGreaterThan(settled.listInk, 0, step)
            XCTAssertEqual(commits[0].listInk, settled.listInk, step)
        }
    }

    private func openWindow<Content: Scene>(_ scene: NSHostingSceneRepresentation<Content>) throws -> NSWindow {
        let before = NSApplication.shared.windows
        scene.environment.openWindow(id: "setup-layout-test")
        var opened: NSWindow?
        pump(5) {
            opened = NSApplication.shared.windows.first { !before.contains($0) && $0.contentView != nil }
            return opened != nil
        }
        let window = try XCTUnwrap(opened)
        window.appearance = NSAppearance(named: .aqua)
        return window
    }

    private func scrollToEnd(_ window: NSWindow) {
        guard let document = window.contentView?.firstDescendant(NSScrollView.self)?.documentView else {
            return XCTFail("The setup page did not scroll")
        }
        document.scroll(NSPoint(x: 0, y: document.frame.height))
        pump(0.1)
    }

    /// Runs the main run loop, which must not already be inside a main-queue block: keep callers synchronous.
    @discardableResult
    private func pump(_ seconds: Double, until done: () -> Bool = { false }) -> Bool {
        let limit = Date(timeIntervalSinceNow: seconds)
        while Date() < limit {
            if done() { return true }
            RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.02))
        }
        return done()
    }

    private func makeController() throws -> SetupAppController {
        let support = FileManager.default.temporaryDirectory.appending(path: "SetupWindowLayoutTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: support) }
        #if DEBUG
        let configuration = "debug"
        #else
        let configuration = "release"
        #endif
        let worker = root.appending(path: "Packages/LabelMac/.build/\(configuration)/label-render-worker")
        XCTAssertTrue(FileManager.default.isExecutableFile(atPath: worker.path))
        return SetupAppController(supportDirectory: support, workerExecutable: worker)
    }

    private var root: URL {
        var value = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { value.deleteLastPathComponent() }
        return value
    }

    private func fixture(_ name: String) -> URL { root.appending(path: "Fixtures/generated/\(name).pdf") }
}

private struct Commit: Equatable {
    /// In the scrolled page's coordinates.
    let split: NSRect
    let panes: [NSRect]
    /// Dark pixels in the region list's committed layers.
    let listInk: Int
    let problems: [String]
}

@MainActor
private final class CommitRecorder {
    var ignored: NSWindow?
    private var commits: [Commit] = []
    private var observer: CFRunLoopObserver?

    init() {
        // Core Animation commits from an observer of the same activities at order 2,000,000.
        observer = CFRunLoopObserverCreateWithHandler(nil,
            CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.exit.rawValue, true, CFIndex.max) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.record() }
        }
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
    }

    func stop() { if let observer { CFRunLoopObserverInvalidate(observer) } }

    /// Commits so far that contained the editor, without consecutive repeats.
    func take() -> [Commit] {
        defer { commits = [] }
        return commits
    }

    private func record() {
        for window in NSApplication.shared.windows where window !== ignored && window.isVisible {
            guard let split = window.contentView?.firstDescendant(NSSplitView.self) else { continue }
            let commit = describe(split)
            if commits.last != commit { commits.append(commit) }
        }
    }

    private func describe(_ split: NSSplitView) -> Commit {
        let page = split.enclosingScrollView?.documentView
        let area = split.convert(split.bounds, to: page)
        let panes = split.arrangedSubviews.map { $0.convert($0.bounds, to: page) }
        var problems: [String] = []
        if area.height < 500 { problems.append("editor height \(area.height)") }
        if panes.count == 2 {
            if panes[0].width < 180 || panes[1].width < 480 - 0.5 { problems.append("pane widths \(panes.map(\.width))") }
            if panes[0].maxX > panes[1].minX { problems.append("columns overlap \(panes)") }
            if panes.contains(where: { abs($0.height - area.height) > 0.5 }) { problems.append("pane heights \(panes.map(\.height))") }
        } else { problems.append("\(panes.count) panes") }
        page?.forEachLeaf { view in
            guard !view.isDescendant(of: split), !view.isHidden else { return }
            let frame = view.convert(view.bounds, to: page)
            if frame.intersects(area.insetBy(dx: 1, dy: 1)) { problems.append("\(type(of: view)) \(frame) covers the editor") }
        }
        return Commit(split: area, panes: panes, listInk: split.arrangedSubviews.first.map(ink) ?? 0, problems: problems)
    }

    /// Draws the layers as they were committed; it does not ask any view to draw.
    private func ink(_ view: NSView) -> Int {
        let width = Int(view.bounds.width), height = Int(view.bounds.height)
        guard let layer = view.layer, (1...4_000).contains(width), (1...4_000).contains(height),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return 0 }
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        layer.render(in: context)
        guard let data = context.data else { return 0 }
        return UnsafeRawBufferPointer(start: data, count: width * height).reduce(0) { $0 + ($1 < 110 ? 1 : 0) }
    }
}

private extension NSView {
    func firstDescendant<T: NSView>(_ kind: T.Type) -> T? {
        if let match = self as? T { return match }
        return subviews.lazy.compactMap { $0.firstDescendant(kind) }.first
    }

    func forEachLeaf(_ body: (NSView) -> Void) {
        if subviews.isEmpty { body(self) } else { subviews.forEach { $0.forEachLeaf(body) } }
    }
}
