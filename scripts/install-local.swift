// First install of the offline app only. No privileged helper, queue or device access.
import Darwin
import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data(("Install failed: " + message + "\n").utf8))
    exit(1)
}

let environment = ProcessInfo.processInfo.environment
guard geteuid() != 0, environment["SUDO_UID"] == nil else { fail("Run without sudo.") }
guard CommandLine.arguments.count == 2 else { fail("Use make install.") }
let files = FileManager.default
let name = "Label Printer Driver Setup.app"
let source = URL(fileURLWithPath: CommandLine.arguments[1])
guard source.lastPathComponent == name else { fail("Unexpected bundle name.") }
let path = environment["INSTALL_DIR"] ?? files.homeDirectoryForCurrentUser.appendingPathComponent("Applications").path
guard path.hasPrefix("/") else { fail("INSTALL_DIR must be an absolute directory path.") }
let directory = URL(fileURLWithPath: path, isDirectory: true)
let destination = directory.appendingPathComponent(name)

func install() throws {
    try files.createDirectory(at: directory, withIntermediateDirectories: true)
    guard try directory.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink == false else {
        fail("Refusing a symlinked install directory.")
    }
    let staging = directory.appendingPathComponent(".label-setup-" + UUID().uuidString)
    try files.createDirectory(at: staging, withIntermediateDirectories: false,
                              attributes: [.posixPermissions: 0o700])
    defer { try? files.removeItem(at: staging) }
    let copy = staging.appendingPathComponent(name)
    try files.copyItem(at: source, to: copy)
    for item in [copy, copy.appendingPathComponent("Contents/MacOS/label-render-worker")] {
        let verify = Process()
        verify.executableURL = URL(fileURLWithPath: "/usr/bin/codesign")
        verify.arguments = ["--verify", "--strict", item.path]
        try verify.run()
        verify.waitUntilExit()
        guard verify.terminationStatus == 0 else { throw InstallError("Signature verification failed.") }
    }

    // Publish on the same volume in one operation. Never replace or follow an
    // existing destination, even if it appeared while the copy was in progress.
    guard renamex_np(copy.path, destination.path, UInt32(RENAME_EXCL)) == 0 else {
        if errno == EEXIST {
            throw InstallError("Already exists at \(destination.path). Quit and move it aside before retrying.")
        }
        throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
}

struct InstallError: Error, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}

do {
    try install()
    print("Installed offline setup app at \(destination.path)")
    print("No printer queue was installed. No labels were sent.")
} catch {
    fail(String(describing: error))
}
