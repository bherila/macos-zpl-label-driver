import Darwin
import Foundation
import LabelCore

/// One management lock, independent of queue names, USB aliases and the
/// removable payload tree. A future package must provision the private
/// directory separately. This API never creates it or elevates its caller.
public struct MacQueueInstallationLock: QueueInstallationLock {
    private let directory: URL
    private let owner: uid_t
    private let group: gid_t
    static let domain = "queue-installation-v1"

    public init() {
        directory = URL(fileURLWithPath: Self.folder)
        owner = 0
        group = 0
    }

    // An unprivileged test exercises the identical lock against a private directory.
    package init(testDirectory: URL) {
        directory = testDirectory
        owner = geteuid()
        group = getegid()
    }

    public func withExclusiveAccess<T>(_ operation: () throws -> T) throws -> T {
        guard geteuid() == owner, directory.isFileURL else {
            throw PhysicalDeviceLeaseError.invalidLockDirectory
        }
        let fd = open(directory.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW_ANY | O_DIRECTORY)
        guard fd >= 0 else { throw PhysicalDeviceLeaseError.invalidLockDirectory }
        defer { close(fd) }
        var root = stat()
        guard fstat(fd, &root) == 0, root.st_uid == owner, root.st_gid == group,
              root.st_mode & 0o7777 == 0o700, noExtendedACL(fd) else {
            throw PhysicalDeviceLeaseError.invalidLockDirectory
        }
        let identity = try PhysicalDeviceIdentity(stableIdentifier: Self.domain)
        let lease = try PhysicalDeviceLease(acquiring: identity, inExistingDirectory: directory)
        defer { lease.release() }
        var named = stat()
        guard lstat(directory.path, &named) == 0,
              named.st_dev == root.st_dev, named.st_ino == root.st_ino else {
            throw PhysicalDeviceLeaseError.invalidLockDirectory
        }
        return try operation()
    }

    package static let folder = "/Library/Printers/LabelPrinterDriver-Coordination"

    /// Removes the folder the lock lives in, the lock and the one other file a package put there.
    /// Anything else in it stops the removal of the folder. Whoever was waiting for the lock is
    /// refused, because the folder it checks is gone.
    ///
    /// The other file goes last. It is the uninstaller, so until then an interrupted removal can be
    /// run again, and after that only the empty folder is left, which the package clears itself.
    ///
    /// - Parameter check: runs while the lock is held, before anything is removed.
    package func removeFolder(containing companion: String, after check: () throws -> Void) throws {
        try withExclusiveAccess {
            try check()
            let fd = open(directory.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW_ANY | O_DIRECTORY)
            guard fd >= 0 else { throw PhysicalDeviceLeaseError.invalidLockDirectory }
            defer { close(fd) }
            let lock = try PhysicalDeviceIdentity(stableIdentifier: Self.domain).filename
            let entries = try FileManager.default.contentsOfDirectory(atPath: directory.path)
            guard Set(entries).isSubset(of: [companion, lock]) else {
                throw PhysicalDeviceLeaseError.unsafeLockFile
            }
            for name in [lock, companion] where unlinkat(fd, name, 0) != 0 && errno != ENOENT {
                throw PhysicalDeviceLeaseError.systemFailure
            }
            guard rmdir(directory.path) == 0 else { throw PhysicalDeviceLeaseError.systemFailure }
        }
    }
}

/// On Darwin the descriptor query reports ENOENT when no extended ACL exists.
/// A grant, an unfamiliar ACL or an inspection error all refuse admission.
package func noExtendedACL(_ descriptor: Int32) -> Bool {
    if let acl = acl_get_fd_np(descriptor, ACL_TYPE_EXTENDED) {
        acl_free(UnsafeMutableRawPointer(acl))
        return false
    }
    return errno == ENOENT
}
