import Darwin
import Foundation
import LabelCore
import XCTest
@testable import LabelInstaller

/// The installer's own steps on real files in a temporary folder. The queue exists only in memory;
/// scripts/test-queue-pkg.sh runs the real package on a hosted Mac.
final class QueueInstallerTests: XCTestCase {
    private typealias Sink = QueueInstallationFilesTests.Sink
    private var parent: URL!
    private var scheduler: QueueInstallationFilesTests.Scheduler!
    private var timesForgotten = 0
    private var root: URL { parent.appendingPathComponent("Queue") }
    private var support: URL { parent.appendingPathComponent("Support") }
    private var payload: URL { parent.appendingPathComponent("Payload") }

    override func setUpWithError() throws {
        let path = try XCTUnwrap(realpath(NSTemporaryDirectory(), nil))
        defer { free(path) }
        parent = URL(fileURLWithPath: String(cString: path)).appendingPathComponent(UUID().uuidString)
        scheduler = .init()
        timesForgotten = 0
        for (folder, mode) in [(parent!, mode_t(0o755)), (support, 0o700), (payload, 0o755)] {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
            XCTAssertEqual(chown(folder.path, geteuid(), getegid()), 0)
            XCTAssertEqual(chmod(folder.path, mode), 0)
        }
        try Data("tool".utf8).write(to: support.appendingPathComponent(QueueInstaller.toolName))
        // Signed by Apple, so its signature is valid wherever it is copied.
        try FileManager.default.copyItem(
            at: URL(fileURLWithPath: "/usr/bin/true"), to: payload.appendingPathComponent("labelcapture-filter"))
        try describe(program: root.path + "/labelcapture-filter")
    }

    override func tearDownWithError() throws { try FileManager.default.removeItem(at: parent) }

    private func describe(program: String) throws {
        try Data("*PPD-Adobe: \"4.3\"\n*cupsFilter: \"application/pdf 0 \(program)\"\n".utf8)
            .write(to: payload.appendingPathComponent("label.ppd"))
    }

    private func installer(user: uid_t = geteuid()) -> QueueInstaller {
        QueueInstaller(
            root: root.path, supportFolder: support.path, user: user,
            makeSink: { [scheduler] intent, fresh in
                Sink(files: try QueueInstallationFiles(
                    intent: intent, payload: fresh.map { ($0.filter, $0.description) },
                    owner: geteuid(), group: getegid()), scheduler: scheduler!, filter: intent.filter)
            },
            forgetPackage: { [weak self] in self?.timesForgotten += 1 })
    }

    private func names(_ folder: URL) throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
    }

    private func expect(_ failure: QueueInstaller.Failure, _ body: () throws -> Void, line: UInt = #line) {
        XCTAssertThrowsError(try body(), line: line) { XCTAssertEqual($0 as? QueueInstaller.Failure, failure, line: line) }
    }

    private func expectManualCheck(_ body: () throws -> Void, line: UInt = #line) {
        XCTAssertThrowsError(try body(), line: line) {
            guard case .needsManualCheck? = $0 as? QueueInstaller.Failure else { return XCTFail("\($0)", line: line) }
        }
    }

    func testInstallThenUninstallLeavesNothing() throws {
        let name = try installer().install(from: payload)
        XCTAssertNotNil(name.wholeMatch(of: #/LabelTestQueue_[0-9a-f]{32}/#))
        XCTAssertNotNil(scheduler.queue)
        XCTAssertEqual(try names(root), ["OWNERSHIP", "label.ppd", "labelcapture-filter"])
        XCTAssertEqual(timesForgotten, 0)

        try installer().uninstall()
        XCTAssertNil(scheduler.queue)
        XCTAssertEqual(try names(parent), ["Payload"])
        XCTAssertEqual(timesForgotten, 1)
        // Once more is harmless.
        try installer().uninstall()
    }

    func testASecondInstallationIsRefusedAndTheFirstStays() throws {
        _ = try installer().install(from: payload)
        expect(.alreadyInstalled) { _ = try installer().install(from: payload) }
        XCTAssertEqual(try names(root), ["OWNERSHIP", "label.ppd", "labelcapture-filter"])
        XCTAssertTrue(try names(support).contains(QueueInstaller.toolName))
    }

    func testADamagedPackageLeavesNothing() throws {
        try describe(program: "/bin/sh")
        expect(.payloadUnusable("the printer description runs something else")) {
            _ = try installer().install(from: payload)
        }
        XCTAssertEqual(try names(parent), ["Payload"])
    }

    func testAnUnsignedFilterLeavesNothing() throws {
        try Data("#!/bin/sh\n".utf8).write(to: payload.appendingPathComponent("labelcapture-filter"))
        expect(.payloadUnusable("the filter is not signed")) { _ = try installer().install(from: payload) }
        XCTAssertEqual(try names(parent), ["Payload"])
        XCTAssertEqual(timesForgotten, 1)
    }

    func testAQueueWithJobsStays() throws {
        _ = try installer().install(from: payload)
        scheduler.hasJobs = true
        expect(.jobsOutstanding) { try installer().uninstall() }
        XCTAssertNotNil(scheduler.queue)
        XCTAssertEqual(try names(root).count, 3)
        XCTAssertEqual(timesForgotten, 0)
    }

    func testAnInterruptedUninstallIsFinished() throws {
        // The queue and files are gone, the folder is not.
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        try installer().uninstall()
        XCTAssertEqual(try names(parent), ["Payload"])
    }

    func testAFolderWithoutAReceiptIsKeptUnlessEmpty() throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        try Data().write(to: root.appendingPathComponent("someone's file"))
        expectManualCheck { try installer().uninstall() }
        XCTAssertEqual(try names(root), ["someone's file"])
        XCTAssertTrue(try names(support).contains(QueueInstaller.toolName))
    }

    func testAReceiptCannotNameAnotherQueue() throws {
        let name = try installer().install(from: payload)
        let receipt = root.appendingPathComponent("OWNERSHIP")
        let text = try String(contentsOf: receipt, encoding: .utf8)
        // Each breaks one rule only: the prefix, the length, the digits.
        for other in ["OtherTestQueue_" + name.suffix(32), name + "0", name.dropLast() + "g"] {
            try Data(text.replacingOccurrences(of: "queue=\(name)\n", with: "queue=\(other)\n").utf8).write(to: receipt)
            XCTAssertEqual(chmod(receipt.path, 0o644), 0)
            expectManualCheck { try installer().uninstall() }
            XCTAssertNotNil(scheduler.queue)
            XCTAssertEqual(try names(root).count, 3)
        }
    }

    func testAReceiptCannotNameAnotherFolder() throws {
        _ = try installer().install(from: payload)
        let other = parent.appendingPathComponent("Other"), receipt = root.appendingPathComponent("OWNERSHIP")
        let text = try String(contentsOf: receipt, encoding: .utf8)
        XCTAssertTrue(text.contains(root.path))
        try Data(text.replacingOccurrences(of: root.path, with: other.path).utf8).write(to: receipt)
        XCTAssertEqual(chmod(receipt.path, 0o644), 0)
        // The other folder fits the receipt exactly and no queue disagrees, so only its name can stop this.
        try FileManager.default.copyItem(at: root, to: other)
        scheduler.queue = nil
        expectManualCheck { try installer().uninstall() }
        XCTAssertEqual(try names(other).count, 3)
        XCTAssertEqual(try names(root).count, 3)
    }

    func testTheUninstallerStaysWhileTheFilesDo() throws {
        // As if another installation finished after this one's files were removed.
        _ = try installer().install(from: payload)
        expect(.alreadyInstalled) { try installer().removeSupport() }
        XCTAssertTrue(try names(support).contains(QueueInstaller.toolName))
        XCTAssertEqual(timesForgotten, 0)
    }

    func testAChangedFileStopsTheUninstall() throws {
        _ = try installer().install(from: payload)
        try Data("changed".utf8).write(to: root.appendingPathComponent("label.ppd"))
        expectManualCheck { try installer().uninstall() }
        XCTAssertTrue(try names(root).contains("label.ppd"))
        XCTAssertTrue(try names(support).contains(QueueInstaller.toolName))
    }

    func testAnUnknownFileInTheSupportFolderKeepsIt() throws {
        _ = try installer().install(from: payload)
        try Data().write(to: support.appendingPathComponent("notes"))
        expectManualCheck { try installer().uninstall() }
        XCTAssertTrue(try names(support).contains("notes"))
        XCTAssertTrue(try names(support).contains(QueueInstaller.toolName))
    }

    func testOnlyTheExpectedUserMayChangeAnything() throws {
        let other = installer(user: geteuid() + 1)
        expect(.needsAdministrator) { _ = try other.install(from: payload) }
        expect(.needsAdministrator) { try other.uninstall() }
        XCTAssertEqual(try names(parent), ["Payload", "Support"])
    }
}
