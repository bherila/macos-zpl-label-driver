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
        directory = URL(fileURLWithPath: "/Library/Printers/LabelPrinterDriver-Coordination")
        owner = 0
        group = 0
    }

    // An unprivileged test exercises the identical lock against a private directory.
    init(testDirectory: URL) {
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
