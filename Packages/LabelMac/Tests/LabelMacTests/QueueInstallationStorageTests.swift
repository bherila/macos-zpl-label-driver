import Darwin
import Foundation
import XCTest
import LabelCore
@testable import LabelMac

final class QueueInstallationStorageTests: XCTestCase {
    private func folder() throws -> URL {
        let path = try XCTUnwrap(realpath(NSTemporaryDirectory(), nil))
        defer { free(path) }
        let url = URL(fileURLWithPath: String(cString: path), isDirectory: true)
            .appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        addTeardownBlock { try FileManager.default.removeItem(at: url) }
        return url
    }

    func testManagementClaimSpansProcessAndErrorBoundaries() throws {
        let directory = try folder()
        let lock = MacQueueInstallationLock(testDirectory: directory)
        let child = Process()
        child.executableURL = Bundle(for: Self.self).bundleURL.deletingLastPathComponent()
            .appendingPathComponent("label-driver-diagnostics")
        child.arguments = ["--hold-device-lease", directory.path, MacQueueInstallationLock.domain, "5000"]
        let output = Pipe()
        child.standardOutput = output
        try child.run()
        XCTAssertEqual(output.fileHandleForReading.availableData, Data("lease-acquired\n".utf8))
        XCTAssertThrowsError(try lock.withExclusiveAccess { XCTFail("contended entry") }) {
            XCTAssertEqual($0 as? PhysicalDeviceLeaseError, .alreadyHeld)
        }
        child.terminate()
        child.waitUntilExit()
        enum Failure: Error { case interrupted }
        XCTAssertThrowsError(try lock.withExclusiveAccess {
            XCTAssertThrowsError(try lock.withExclusiveAccess { XCTFail("nested entry") }) {
                XCTAssertEqual($0 as? PhysicalDeviceLeaseError, .alreadyHeld)
            }
            throw Failure.interrupted
        }) { XCTAssertTrue($0 is Failure) }
        XCTAssertEqual(try lock.withExclusiveAccess { 7 }, 7)
        XCTAssertEqual(chmod(directory.path, 0o755), 0)
        XCTAssertThrowsError(try lock.withExclusiveAccess { XCTFail("insecure directory") }) {
            XCTAssertEqual($0 as? PhysicalDeviceLeaseError, .invalidLockDirectory)
        }
    }

    private func receipt(_ root: URL) throws -> QueueInstallationOwnershipRecord {
        func artifact(_ kind: QueueInstallationArtifactKind, _ name: String, _ mode: Int,
                      _ digest: String? = nil) throws -> PlannedFileArtifact {
            try PlannedFileArtifact(kind: kind, path: AbsolutePath(root.path + name),
                                    mode: POSIXMode(mode), contentSHA256: digest)
        }
        let filter = try artifact(.filterExecutable, "/filter", 0o755, String(repeating: "a", count: 64))
        let intent = try QueueInstallationIntent(queue: PlannedSchedulerQueue(name: "Test"),
            destination: .inertDiscardSink, protectedRoot: artifact(.protectedRoot, "", 0o755),
            ownershipRecord: artifact(.ownershipRecord, "/OWNERSHIP", 0o644), filter: filter,
            printerDescription: artifact(.printerDescription, "/test.ppd", 0o644, String(repeating: "b", count: 64)),
            descriptionInvokesFilter: PrinterDescriptionFilterBinding(invoking: filter),
            stagingPolicy: QueueInstallationStagingPolicy(permittedStagingParents: [
                AbsolutePath(root.deletingLastPathComponent().path)]))
        return try QueueInstallationOwnershipRecord(
            transactionID: QueueInstallationTransactionID(hex: String(repeating: "a", count: 32)),
            intent: intent, phase: .inProgress,
            createdArtifacts: [.file(intent.protectedRoot.path), .file(intent.ownershipRecord.path)])
    }

    func testReplacedRootCannotRedirectAnOpenJournal() throws {
        let root = try folder()
        XCTAssertEqual(chmod(root.path, 0o755), 0)
        let initial = try receipt(root)
        let fd = open(root.path, O_RDONLY | O_DIRECTORY | O_CLOEXEC)
        defer { close(fd) }
        let journal = try QueueInstallationJournal(directory: fd, artifact: initial.journalArtifact)
        let moved = root.appendingPathExtension("moved")
        try FileManager.default.moveItem(at: root, to: moved)
        defer { try? FileManager.default.removeItem(at: moved) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        XCTAssertEqual(chmod(root.path, 0o755), 0)
        XCTAssertEqual(journal.read(maximumByteCount: 1024), .queryFailed)
        XCTAssertThrowsError(try journal.persist(initial.canonicalText, replacing: nil)) {
            XCTAssertEqual($0 as? QueueInstallationError, .invalidOwnership)
        }
        for url in [root, moved] {
            XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: url.path).isEmpty)
        }
    }

    func testColdReadDurableReplacementAndConflictLeaveOnlyTheLastReceipt() throws {
        let root = try folder()
        XCTAssertEqual(chmod(root.path, 0o755), 0)
        let initial = try receipt(root)
        let fd = open(root.path, O_RDONLY | O_DIRECTORY | O_CLOEXEC)
        defer { close(fd) }
        let journal = try QueueInstallationJournal(directory: fd, artifact: initial.journalArtifact)
        let text = initial.canonicalText
        XCTAssertEqual(journal.read(maximumByteCount: 0), .confirmedAbsent)
        XCTAssertEqual(try journal.persist(text, replacing: nil), .synchronizedToStorage)
        XCTAssertEqual(journal.read(maximumByteCount: text.utf8.count - 1), .exceededMaximumByteCount)
        XCTAssertThrowsError(try journal.persist(text, replacing: nil))
        let changed = initial.markingResidual().canonicalText
        XCTAssertEqual(try journal.persist(changed, replacing: text), .synchronizedToStorage)
        XCTAssertThrowsError(try journal.persist(text, replacing: text))
        let reopened = try QueueInstallationJournal(directory: fd, artifact: initial.journalArtifact)
        guard case let .present(metadata, recovered) = reopened.read(maximumByteCount: changed.utf8.count) else {
            return XCTFail("read failed")
        }
        XCTAssertEqual(metadata.uid, Int(geteuid()))
        XCTAssertEqual(try QueueInstallationOwnershipRecord.decode(recovered), initial.markingResidual())
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: root.path), ["OWNERSHIP"])
        let file = root.appendingPathComponent("OWNERSHIP")
        let other = root.appendingPathComponent("foreign")
        try FileManager.default.moveItem(at: file, to: other)
        try FileManager.default.createSymbolicLink(at: file, withDestinationURL: other)
        XCTAssertEqual(journal.read(maximumByteCount: changed.utf8.count), .queryFailed)
        XCTAssertThrowsError(try journal.persist(text, replacing: changed))
        XCTAssertEqual(try Data(contentsOf: other), Data(changed.utf8))
    }
}
