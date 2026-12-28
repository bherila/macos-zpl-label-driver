import AppKit
import LabelCore
import SwiftUI
import XCTest
@testable import LabelMac
@testable import LabelSetupApp

/// Issue #119. Hosts the app's own root view in real windows and records the editor's split view after
/// every run-loop commit, so a first pass that later corrects itself is still seen.
@MainActor
final class SetupWindowLayoutTests: XCTestCase {
    func testExploreHostedWindows() throws {
        for width: CGFloat in [820, 1_200, 1_728] { try explore("hosted-\(Int(width))", width: width) }
    }

    func testExploreRealWindowGroup() throws {
        let controller = try makeController()
        let scene = NSHostingSceneRepresentation {
            WindowGroup("Synthetic layout", id: "layout") { SetupRootView(controller: controller) }
        }
        NSApplication.shared.addSceneRepresentation(scene)
        try run("group", controller) {
            let before = Set(NSApplication.shared.windows.map(ObjectIdentifier.init))
            scene.environment.openWindow(id: "layout")
            var found: NSWindow?
            _ = self.pump(5) {
                found = NSApplication.shared.windows.first { !before.contains(ObjectIdentifier($0)) && $0.contentView != nil }
                return found != nil
            }
            return found
        }
    }

    private func explore(_ name: String, width: CGFloat) throws {
        let controller = try makeController()
        try run(name, controller) {
            let window = UnconstrainedWindow(contentRect: NSRect(x: 0, y: 0, width: width, height: 760),
                styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
            window.contentViewController = NSHostingController(rootView: SetupRootView(controller: controller))
            window.isReleasedWhenClosed = false
            window.setContentSize(NSSize(width: width, height: 760))
            return window
        }
    }

    private func run(_ name: String, _ controller: SetupAppController, makeWindow: @MainActor () -> NSWindow?) throws {
        _ = NSApplication.shared
        print("LAYOUT119 screen \(NSScreen.screens.map { "\($0.frame) x\($0.backingScaleFactor)" }) os \(ProcessInfo.processInfo.operatingSystemVersionString)")
        let documents = try XCTUnwrap(controller.documents)
        let recorder = Recorder(name)
        defer { recorder.stop() }
        recorder.phase = "window1-empty"
        guard let first = makeWindow() else { return XCTFail("\(name): no window") }
        first.appearance = NSAppearance(named: .aqua)
        recorder.windows = [first]
        recorder.sample("created")
        first.orderFrontRegardless()
        recorder.sample("ordered")
        pump(0.5)
        recorder.dump(first)
        // The Open buttons are at the end of the setup page.
        if let scroll = recorder.outerScroll(first), let document = scroll.documentView {
            document.scroll(NSPoint(x: 0, y: document.isFlipped ? document.frame.height : 0))
        }
        pump(0.2)
        recorder.phase = "window1-open"
        var film = Film(first)
        documents.open(fixture("letter-one"), mode: .manual)
        XCTAssertTrue(pump(20) { documents.editor != nil && !documents.isOpening })
        recorder.sample("editor-published")
        pump(0.7)
        recorder.report(film.stop(), first)
        recorder.dump(first)

        recorder.phase = "window2-editor"
        guard let second = makeWindow() else { return XCTFail("\(name): no second window") }
        second.appearance = NSAppearance(named: .aqua)
        recorder.windows = [first, second]
        recorder.sample("created")
        film = Film(second)
        second.orderFrontRegardless()
        recorder.sample("ordered")
        pump(0.7)
        recorder.report(film.stop(), second)

        recorder.phase = "window2-scroll"
        film = Film(second)
        if let split = recorder.split(second) { split.scrollToVisible(split.bounds) }
        pump(0.7)
        recorder.report(film.stop(), second)

        for round in 0..<4 {
            recorder.phase = "reopen\(round)"
            let previous = documents.editor
            film = Film(round % 2 == 0 ? first : second)
            documents.open(fixture(round % 2 == 0 ? "a4-one" : "letter-one"), mode: .manual)
            XCTAssertTrue(pump(20) { documents.editor !== previous && !documents.isOpening })
            recorder.sample("editor-published")
            pump(0.5)
            recorder.report(film.stop(), round % 2 == 0 ? first : second)
        }
        recorder.phase = "resize"
        for width: CGFloat in [820, 1_000, 1_400, 900, 820] {
            film = Film(first)
            first.setContentSize(NSSize(width: width, height: 760))
            pump(0.3)
            recorder.report(film.stop(), first)
        }
        XCTAssertNil(documents.error)
        for window in [second, first] { window.orderOut(nil); window.close() }
        pump(0.1)
    }

    @discardableResult
    private func pump(_ seconds: Double, until done: () -> Bool = { false }) -> Bool {
        let limit = Date(timeIntervalSinceNow: seconds)
        while Date() < limit {
            if done() { return true }
            _ = RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.02))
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

@MainActor
private final class Recorder: NSObject {
    var windows: [NSWindow] = []
    var phase = "" { didSet { commits = 0; last = [:] } }
    private let name: String
    private var commits = 0
    private var last: [Int: String] = [:]
    private var observer: CFRunLoopObserver?

    init(_ name: String) {
        self.name = name
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(frameChanged(_:)),
                                               name: NSView.frameDidChangeNotification, object: nil)
        // Core Animation commits at order 2,000,000 of the same activities; this runs after it.
        let observer = CFRunLoopObserverCreateWithHandler(nil,
            CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.exit.rawValue, true, CFIndex.max) { _, _ in
            MainActor.assumeIsolated { self.committed() }
        }
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
        self.observer = observer
    }

    func stop() {
        NotificationCenter.default.removeObserver(self)
        if let observer { CFRunLoopObserverInvalidate(observer) }
        observer = nil
    }

    private func log(_ text: String) { print("LAYOUT119 \(name) \(phase) \(text)") }

    @objc private func frameChanged(_ note: Notification) {
        guard let view = note.object as? NSView else { return }
        if let split = view as? NSSplitView {
            log("event split \(short(split.frame)) panes \(split.arrangedSubviews.map { short($0.frame) })")
        } else if let split = view.superview as? NSSplitView {
            log("event pane \(short(view.frame)) in split \(short(split.frame))")
        }
    }

    private func committed() {
        commits += 1
        sample("commit \(commits)")
    }

    func sample(_ label: String) {
        for (index, window) in windows.enumerated() {
            let text = describe(window)
            if last[index] != text { log("w\(index + 1) \(label): \(text)"); last[index] = text }
        }
    }

    private func describe(_ window: NSWindow) -> String {
        guard let content = window.contentView else { return "no content" }
        let size = "window \(Int(window.frame.width))x\(Int(window.frame.height)) visible \(window.isVisible)"
        guard let split = find(content, NSSplitView.self) else { return size + " no split" }
        let panes = split.arrangedSubviews
        let document = split.enclosingScrollView?.documentView
        var foreign: [String] = []
        if let document {
            let area = split.convert(split.bounds, to: document).insetBy(dx: 1, dy: 1)
            leaves(document) { view in
                guard !view.isDescendant(of: split), !view.isHidden else { return }
                let frame = view.convert(view.bounds, to: document)
                if frame.intersects(area) { foreign.append("\(type(of: view)) \(short(frame))") }
            }
        }
        let table = find(split, NSTableView.self)
        return size + " split \(short(split.convert(split.bounds, to: document))) doc \(document.map { short($0.frame) } ?? "-")"
            + " panes \(panes.map { short($0.frame) }) rows \(table?.numberOfRows ?? -1)"
            + " rowviews \(table.map { t in (0..<t.numberOfRows).filter { t.rowView(atRow: $0, makeIfNecessary: false) != nil }.count } ?? -1)"
            + " ink \(panes.map(ink)) overlap \(foreign)"
    }

    /// Dark pixels already in the pane's committed layers. Rendering a layer does not make a view draw.
    private func ink(_ view: NSView) -> Int {
        guard let layer = view.layer, view.bounds.width >= 1, view.bounds.height >= 1,
              view.bounds.width < 4_000, view.bounds.height < 4_000 else { return -1 }
        let width = Int(view.bounds.width), height = Int(view.bounds.height)
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return -1 }
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        layer.render(in: context)
        guard let data = context.data else { return -1 }
        let pixels = UnsafeRawBufferPointer(start: data, count: width * height)
        return pixels.reduce(0) { $0 + ($1 < 110 ? 1 : 0) }
    }

    func split(_ window: NSWindow) -> NSSplitView? { window.contentView.flatMap { find($0, NSSplitView.self) } }

    /// Compares every distinct on-screen frame with the settled one inside each pane.
    func report(_ frames: [Film.Frame], _ window: NSWindow) {
        guard let split = split(window), let last = frames.last else { return log("film: \(frames.count) frames, no split") }
        let height = window.frame.height
        let visible = (split.enclosingScrollView?.documentVisibleRect).map { split.convert($0, from: split.enclosingScrollView!.documentView) }
        let panes = split.arrangedSubviews.prefix(2).map { pane -> CGRect in
            let clipped = visible.map { pane.bounds.intersection(pane.convert($0, from: split)) } ?? pane.bounds
            guard !clipped.isEmpty else { return .zero }
            let r = pane.convert(clipped, to: nil)
            return CGRect(x: r.minX, y: height - r.maxY, width: r.width, height: r.height).insetBy(dx: 2, dy: 2)
        }
        log("film panes on screen \(panes.map { short($0) }) distinct \(frames.count)")
        for frame in frames {
            let parts = panes.map { "ink \(frame.ink($0)) differs \(frame.differs(last, $0))" }
            log("film \(String(format: "%.3f", frame.time)) \(frame.width)x\(frame.height) left[\(parts[0])] right[\(parts[1])]")
        }
    }

    func outerScroll(_ window: NSWindow) -> NSScrollView? {
        window.contentView.flatMap { find($0, NSScrollView.self) }
    }

    func dump(_ window: NSWindow) {
        guard let content = window.contentView else { return }
        var kinds: [String: Int] = [:]
        leaves(content) { kinds["\(type(of: $0))", default: 0] += 1 }
        log("leaves \(kinds.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" })")
    }

    private func leaves(_ view: NSView, _ body: (NSView) -> Void) {
        if view.subviews.isEmpty { body(view) } else { view.subviews.forEach { leaves($0, body) } }
    }

    private func find<T: NSView>(_ view: NSView, _ type: T.Type) -> T? {
        if let match = view as? T { return match }
        return view.subviews.lazy.compactMap { self.find($0, type) }.first
    }

    private func short(_ r: NSRect) -> String {
        "(\(Int(r.minX)),\(Int(r.minY)) \(Int(r.width))x\(Int(r.height)))"
    }
}

private final class UnconstrainedWindow: NSWindow {
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
}

/// Photographs one of this process's own windows from another thread, keeping frames that changed.
private final class Film: @unchecked Sendable {
    struct Frame: Sendable {
        let time: Double, width: Int, height: Int, pixels: [UInt8]
        private func each(_ rect: CGRect, _ body: (Int) -> Void) {
            let x0 = max(0, Int(rect.minX)), x1 = min(width, Int(rect.maxX)), y0 = max(0, Int(rect.minY)), y1 = min(height, Int(rect.maxY))
            guard x0 < x1, y0 < y1 else { return }
            for y in y0..<y1 { for x in x0..<x1 { body(y * width + x) } }
        }
        func ink(_ rect: CGRect) -> Int { var n = 0; each(rect) { if pixels[$0] < 110 { n += 1 } }; return n }
        func differs(_ other: Frame, _ rect: CGRect) -> Int {
            guard other.width == width, other.height == height else { return -1 }
            var n = 0
            each(rect) { if abs(Int(pixels[$0]) - Int(other.pixels[$0])) > 40 { n += 1 } }
            return n
        }
    }
    private typealias Capture = @convention(c) (CGRect, UInt32, UInt32, UInt32) -> Unmanaged<CGImage>?
    private let lock = NSLock(), done = DispatchSemaphore(value: 0)
    private var frames: [Frame] = [], stopping = false

    @MainActor init(_ window: NSWindow) {
        let number = UInt32(max(0, window.windowNumber))
        Thread.detachNewThread { [self] in
            defer { done.signal() }
            guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGWindowListCreateImage") else { return print("LAYOUT119 film unavailable") }
            let capture = unsafeBitCast(symbol, to: Capture.self), start = Date()
            while !lock.withLock({ stopping }) {
                autoreleasepool {
                    guard let image = capture(.null, 8, number, 1 | 16)?.takeRetainedValue() else { return }
                    var pixels = [UInt8](repeating: 255, count: image.width * image.height)
                    pixels.withUnsafeMutableBytes { buffer in
                        CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                                  bytesPerRow: image.width, space: CGColorSpaceCreateDeviceGray(),
                                  bitmapInfo: CGImageAlphaInfo.none.rawValue)?
                            .draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                    }
                    if frames.last?.pixels != pixels {
                        frames.append(Frame(time: Date().timeIntervalSince(start), width: image.width, height: image.height, pixels: pixels))
                    }
                }
                usleep(2_000)
            }
        }
    }

    func stop() -> [Frame] {
        lock.withLock { stopping = true }
        done.wait()
        return frames
    }
}
