import Darwin
import Foundation
import LabelCore

/// Filesystem portion of the installation effect sink. Use only within the
/// installation claim. No scheduler operation, path traversal or elevation.
/// The caller supplies a descriptor for its already reserved payload root.
package final class QueueInstallationJournal {
    private let directory: Int32
    private let artifact: PlannedFileArtifact
    private let owner: uid_t
    private let group: gid_t
    private static let name = "OWNERSHIP"
    private static let limit = QueueInstallationOwnershipRecord.maximumEncodedByteCount

    package init(directory: Int32, artifact: PlannedFileArtifact) throws {
        guard artifact.kind == .ownershipRecord,
              artifact.path.value.hasSuffix("/" + Self.name),
              let parent = artifact.path.parent else { throw QueueInstallationError.invalidPath }
        let pinned = openat(directory, ".", O_RDONLY | O_DIRECTORY | O_CLOEXEC)
        guard pinned >= 0 else { throw QueueInstallationError.invalidOwnership }
        self.directory = pinned
        self.artifact = artifact
        self.owner = geteuid()
        self.group = getegid()
        guard validRoot(at: parent) else { throw QueueInstallationError.invalidOwnership }
    }

    deinit { close(directory) }

    private func validRoot(at parent: AbsolutePath) -> Bool {
        let current = open(parent.value, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW_ANY)
        guard current >= 0 else { return false }
        defer { close(current) }
        var root = stat(), named = stat()
        return fstat(directory, &root) == 0 && fstat(current, &named) == 0
            && root.st_dev == named.st_dev && root.st_ino == named.st_ino
            && root.st_mode & 0o7777 == 0o755 && root.st_uid == owner && root.st_gid == group
            && noExtendedACL(directory)
    }

    package func read(maximumByteCount: Int) -> OwnershipRecordObservation {
        guard maximumByteCount >= 0, let parent = artifact.path.parent, validRoot(at: parent) else { return .queryFailed }
        let fd = openat(directory, Self.name, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
        guard fd >= 0 else { return errno == ENOENT ? .confirmedAbsent : .queryFailed }
        defer { close(fd) }
        var info = stat()
        guard fstat(fd, &info) == 0, info.st_mode & S_IFMT == S_IFREG, info.st_nlink == 1,
              info.st_mode & 0o7777 == 0o644, info.st_uid == owner, info.st_gid == group,
              info.st_size >= 0, noExtendedACL(fd) else { return .queryFailed }
        guard info.st_size <= min(maximumByteCount, Self.limit) else { return .exceededMaximumByteCount }
        var bytes = [UInt8](repeating: 0, count: Int(info.st_size) + 1)
        let length = bytes.count
        guard Darwin.read(fd, &bytes, length) == length - 1,
              let text = String(bytes: bytes.dropLast(), encoding: .utf8),
              let state = try? ObservedFileState(kind: .regularFile, uid: Int(info.st_uid), gid: Int(info.st_gid),
                  modeBits: 0o644, accessControl: .noWriteGrantsBeyondOwner)
        else { return .queryFailed }
        return .present(state, text)
    }

    /// Match the last durable bytes before replacing. The lock serializes
    /// cooperating writers. An uncooperative administrator is outside that guarantee.
    package func persist(_ text: String, replacing previous: String?) throws -> JournalDurability {
        guard let parent = artifact.path.parent, validRoot(at: parent) else {
            throw QueueInstallationError.invalidOwnership
        }
        let record = try QueueInstallationOwnershipRecord.decode(text)
        guard record.journalArtifact == artifact, record.canonicalText.utf8.elementsEqual(text.utf8)
        else { throw QueueInstallationError.invalidRecord }
        if let previous {
            let prior = try QueueInstallationOwnershipRecord.decode(previous)
            guard record.transactionID == prior.transactionID, record.intent == prior.intent
            else { throw QueueInstallationError.transactionMismatch }
        }
        let temporary = ".receipt-" + UUID().uuidString
        let fd = openat(directory, temporary, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw QueueInstallationError.effectFailed }
        var published = false
        defer {
            close(fd)
            if !published { unlinkat(directory, temporary, 0) }
        }
        let bytes = Array(text.utf8)
        guard Darwin.write(fd, bytes, bytes.count) == bytes.count, fchmod(fd, 0o644) == 0,
              noExtendedACL(fd), fcntl(fd, F_FULLFSYNC) == 0
        else { throw QueueInstallationError.journalWriteNotDurable }
        switch (previous, read(maximumByteCount: Self.limit)) {
        case (nil, .confirmedAbsent): break
        case let (.some(expected), .present(_, actual)) where expected.utf8.elementsEqual(actual.utf8): break
        default: throw QueueInstallationError.effectFailed
        }
        let flags = previous == nil ? UInt32(RENAME_EXCL) : 0
        guard renameatx_np(directory, temporary, directory, Self.name, flags) == 0
        else { throw QueueInstallationError.effectFailed }
        published = true
        return fcntl(directory, F_FULLFSYNC) == 0 ? .synchronizedToStorage : .notSynchronized
    }
}
