import CryptoKit
import Darwin
import Foundation
import LabelCore
import LabelMac
import Security

/// The filesystem half of the installation effect sink: the protected folder
/// and the three files directly inside it. Use only within the installation
/// claim. It never elevates; without root rights its steps simply fail.
///
/// Every step works from an open folder descriptor and follows no symbolic
/// link in any part of a path. A removal compares the object it holds open with the one
/// at the name immediately before unlinking. Those are two system calls, so
/// this relies on the folder being writable by root alone.
struct QueueInstallationFiles {
    enum PayloadError: Error, Equatable { case digestMismatch(QueueInstallationArtifactKind) }

    static let maximumFileBytes = 256 << 20

    private let intent: QueueInstallationIntent
    /// Contents by path, for the files an installation writes.
    private let payload: [AbsolutePath: Data]
    private let owner: uid_t
    private let group: gid_t

    /// - Parameters:
    ///   - payload: the filter and the printer description, or nil to only
    ///     check and remove what an earlier run installed.
    ///   - owner: always root, except in a test. A test runs the identical code
    ///     as another user, whose files then count as root's.
    init(
        intent: QueueInstallationIntent, payload: (filter: Data, printerDescription: Data)?,
        owner: uid_t = 0, group: gid_t = 0
    ) throws {
        self.intent = intent
        self.owner = owner
        self.group = group
        var contents: [AbsolutePath: Data] = [:]
        if let payload {
            contents[intent.filter.path] = payload.filter
            contents[intent.printerDescription.path] = payload.printerDescription
            for artifact in [intent.filter, intent.printerDescription]
            where Self.digest(contents[artifact.path]!) != artifact.contentSHA256 {
                throw PayloadError.digestMismatch(artifact.kind)
            }
        }
        self.payload = contents
    }

    static func digest(_ data: some DataProtocol) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Descriptors

    private final class Descriptor {
        let value: Int32
        init?(_ value: Int32) {
            guard value >= 0 else { return nil }
            self.value = value
        }
        deinit { close(value) }
        var status: stat? {
            var info = stat()
            return fstat(value, &info) == 0 ? info : nil
        }
    }

    private func openFolder(_ path: String) -> Descriptor? {
        Descriptor(open(path, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW_ANY))
    }

    private func split(_ path: AbsolutePath) -> (folder: String, name: String) {
        (path.parent?.value ?? "/", String(path.value.split(separator: "/").last!))
    }

    private func isSame(_ one: stat, _ other: stat) -> Bool {
        one.st_dev == other.st_dev && one.st_ino == other.st_ino
    }

    private func status(of name: String, in folder: Descriptor) -> stat? {
        var info = stat()
        return fstatat(folder.value, name, &info, AT_SYMLINK_NOFOLLOW) == 0 ? info : nil
    }

    // MARK: - Reading

    func observeFile(at path: AbsolutePath) -> FileArtifactObservation {
        let (parent, name) = split(path)
        guard let folder = openFolder(parent) else { return errno == ENOENT ? .confirmedAbsent : .queryFailed }
        guard let named = status(of: name, in: folder) else {
            return errno == ENOENT ? .confirmedAbsent : .queryFailed
        }
        if named.st_mode & S_IFMT == S_IFLNK {
            return (try? ObservedFileState(kind: .symbolicLink)).map { .present($0) } ?? .queryFailed
        }
        guard let file = Descriptor(openat(folder.value, name, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)),
              let info = file.status, isSame(info, named) else { return .queryFailed }
        return observe(file, info, at: path).map { .present($0) } ?? .queryFailed
    }

    private func observe(_ file: Descriptor, _ info: stat, at path: AbsolutePath) -> ObservedFileState? {
        var digest: String?
        var signature = ObservedCodeSignature.unknown
        let kind: ObservedFileKind
        switch info.st_mode & S_IFMT {
        case S_IFDIR: kind = .directory
        case S_IFREG:
            kind = .regularFile
            digest = contents(of: file, info).map(Self.digest)
            if path == intent.filter.path { signature = codeSignature(at: path) }
        default: kind = .other
        }
        return try? ObservedFileState(
            kind: kind, uid: reported(info.st_uid, root: owner), gid: reported(info.st_gid, root: group),
            modeBits: Int(info.st_mode & 0o7777), contentSHA256: digest,
            // Any extended entry counts as unknown. None of ours has one.
            accessControl: noExtendedACL(file.value) ? .noWriteGrantsBeyondOwner : .unknown,
            codeSignature: signature,
            directoryIdentity: kind == .directory ? Self.identity(info).map { .known($0) } ?? .unknown : .unknown)
    }

    private func reported(_ id: UInt32, root: UInt32) -> Int {
        id == root ? 0 : id == 0 ? Int(Int32.max) : Int(exactly: id).map { min($0, Int(Int32.max)) }!
    }

    /// An inode number can be reused, so the folder's creation time is part of it.
    private static func identity(_ info: stat) -> DirectoryIdentity? {
        try? DirectoryIdentity(token: [Int(info.st_dev), Int(info.st_ino), info.st_birthtimespec.tv_sec,
                                       info.st_birthtimespec.tv_nsec].map(String.init).joined(separator: "-"))
    }

    private func contents(of file: Descriptor, _ info: stat) -> Data? {
        guard info.st_size <= Self.maximumFileBytes,
              let data = try? FileHandle(fileDescriptor: file.value, closeOnDealloc: false)
                .read(upToCount: Self.maximumFileBytes + 1) ?? Data(),
              data.count == info.st_size else { return nil }
        return data
    }

    private func codeSignature(at path: AbsolutePath) -> ObservedCodeSignature {
        var code: SecStaticCode?
        guard SecStaticCodeCreateWithPath(URL(fileURLWithPath: path.value) as CFURL, [], &code) == errSecSuccess,
              let code else { return .unknown }
        let flags = SecCSFlags(rawValue: kSecCSCheckAllArchitectures | kSecCSStrictValidate)
        return SecStaticCodeCheckValidity(code, flags, nil) == errSecSuccess ? .valid : .invalidOrAbsent
    }

    // MARK: - Creating

    func createProtectedRoot(
        _ artifact: PlannedFileArtifact, inside parent: AbsolutePath, ifParentIdentityMatches identity: DirectoryIdentity
    ) throws -> ProtectedRootReservation {
        guard artifact == intent.protectedRoot, parent == intent.stagingParent else {
            throw QueueInstallationError.preconditionsIntentMismatch
        }
        guard let folder = openFolder(parent.value), let info = folder.status,
              Self.identity(info) == identity else { return .parentIdentityChanged }
        let name = split(artifact.path).name
        guard mkdirat(folder.value, name, 0o700) == 0 else { throw QueueInstallationError.effectFailed }
        guard let root = Descriptor(openat(folder.value, name, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)),
              fchown(root.value, owner, group) == 0, fchmod(root.value, mode_t(artifact.mode.rawValue)) == 0,
              synchronize(root), synchronize(folder)
        else { return .unknown }
        return .reserved(identity)
    }

    func createFile(_ artifact: PlannedFileArtifact) throws -> FileArtifactCreation {
        guard intent.stagedPayloadFiles.contains(artifact), let data = payload[artifact.path] else {
            throw QueueInstallationError.preconditionsIntentMismatch
        }
        let (parent, name) = split(artifact.path)
        guard let folder = openFolder(parent) else { throw QueueInstallationError.effectFailed }
        guard let file = Descriptor(openat(
            folder.value, name, O_RDWR | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0o600)) else {
            if errno == EEXIST { return .alreadyPresent }
            throw QueueInstallationError.effectFailed
        }
        let handle = FileHandle(fileDescriptor: file.value, closeOnDealloc: false)
        guard (try? handle.write(contentsOf: data)) != nil, fchown(file.value, owner, group) == 0,
              fchmod(file.value, mode_t(artifact.mode.rawValue)) == 0, synchronize(file), synchronize(folder)
        else {
            // Ours, because O_EXCL made it. If it cannot be taken back, say so.
            guard unlinkat(folder.value, name, 0) == 0 else { return .unknown }
            throw QueueInstallationError.effectFailed
        }
        return .created
    }

    private func synchronize(_ file: Descriptor) -> Bool { fcntl(file.value, F_FULLFSYNC) == 0 }

    // MARK: - Removing

    func removeFile(_ artifact: PlannedFileArtifact) throws -> FileArtifactRemoval {
        guard intent.stagedPayloadFiles.contains(artifact) else {
            throw QueueInstallationError.notOwnedByTransaction
        }
        return try remove(artifact, flags: 0)
    }

    func removeEmptyDirectory(_ artifact: PlannedFileArtifact) throws -> FileArtifactRemoval {
        guard artifact == intent.protectedRoot else { throw QueueInstallationError.notOwnedByTransaction }
        return try remove(artifact, flags: AT_REMOVEDIR)
    }

    private func remove(_ artifact: PlannedFileArtifact, flags: Int32) throws -> FileArtifactRemoval {
        let (parent, name) = split(artifact.path)
        guard let folder = openFolder(parent),
              let file = Descriptor(openat(folder.value, name, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)),
              let info = file.status, let state = observe(file, info, at: artifact.path),
              artifact.validationFailure(against: .present(state)) == nil,
              let named = status(of: name, in: folder), isSame(named, info)
        else { return .artifactChanged }
        guard unlinkat(folder.value, name, flags) == 0 else {
            if errno == ENOTEMPTY { return .artifactChanged }
            throw QueueInstallationError.effectFailed
        }
        return synchronize(folder) ? .removed : .unknown
    }

    // MARK: - Journal

    private func journal() -> QueueInstallationJournal? {
        openFolder(intent.protectedRoot.path.value).flatMap {
            try? QueueInstallationJournal(directory: $0.value, artifact: intent.ownershipRecord)
        }
    }

    func persistOwnershipRecord(
        _ text: String, replacing previous: String?, at artifact: PlannedFileArtifact
    ) throws -> JournalDurability {
        guard artifact == intent.ownershipRecord, let journal = journal() else {
            throw QueueInstallationError.effectFailed
        }
        return try journal.persist(text, replacing: previous)
    }

    func readOwnershipRecord(at artifact: PlannedFileArtifact, maximumByteCount: Int) -> OwnershipRecordObservation {
        guard artifact == intent.ownershipRecord else { return .queryFailed }
        guard let journal = journal() else {
            return observeFile(at: intent.protectedRoot.path).isConfirmedAbsent ? .confirmedAbsent : .queryFailed
        }
        guard case let .present(state, text) = journal.read(maximumByteCount: maximumByteCount) else {
            return journal.read(maximumByteCount: maximumByteCount)
        }
        guard let uid = state.uid, let gid = state.gid, let mapped = try? ObservedFileState(
            kind: state.kind, uid: reported(UInt32(uid), root: owner), gid: reported(UInt32(gid), root: group),
            modeBits: state.modeBits, accessControl: state.accessControl) else { return .queryFailed }
        return .present(mapped, text)
    }

    func removeProtectedRootWithJournal(
        _ root: PlannedFileArtifact, journal artifact: PlannedFileArtifact, ifJournalContentsMatch contents: String
    ) throws -> FileArtifactRemoval {
        guard root == intent.protectedRoot, artifact == intent.ownershipRecord else {
            throw QueueInstallationError.notOwnedByTransaction
        }
        let (parent, name) = split(root.path)
        let journalName = split(artifact.path).name
        guard let folder = openFolder(parent),
              let directory = Descriptor(openat(folder.value, name, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)),
              let info = directory.status, let state = observe(directory, info, at: root.path),
              root.validationFailure(against: .present(state)) == nil,
              case let .present(_, text) = readOwnershipRecord(
                at: artifact, maximumByteCount: QueueInstallationOwnershipRecord.maximumEncodedByteCount),
              text.utf8.elementsEqual(contents.utf8),
              entries(of: directory) == [journalName],
              let named = status(of: name, in: folder), isSame(named, info)
        else { return .artifactChanged }
        guard unlinkat(directory.value, journalName, 0) == 0 else { throw QueueInstallationError.effectFailed }
        guard unlinkat(folder.value, name, AT_REMOVEDIR) == 0, synchronize(folder) else { return .unknown }
        return .removed
    }

    private func entries(of directory: Descriptor) -> [String]? {
        let copy = openat(directory.value, ".", O_RDONLY | O_DIRECTORY | O_CLOEXEC)
        guard copy >= 0 else { return nil }
        guard let stream = fdopendir(copy) else {
            close(copy)
            return nil
        }
        defer { closedir(stream) }
        var names: [String] = []
        errno = 0
        while let entry = readdir(stream) {
            let name = withUnsafeBytes(of: entry.pointee.d_name) {
                String(decoding: $0.prefix(Int(entry.pointee.d_namlen)), as: UTF8.self)
            }
            if name != ".", name != ".." { names.append(name) }
        }
        return errno == 0 ? names : nil
    }
}
