// Installs the offline app only. No privileged helper, queue or device access.
// A first install never replaces anything. --replace swaps in an update.
import AppKit
import Darwin
import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data(("Install failed: " + message + "\n").utf8))
    exit(1)
}

let environment = ProcessInfo.processInfo.environment
guard geteuid() != 0, environment["SUDO_UID"] == nil else { fail("Run without sudo.") }
var arguments = Array(CommandLine.arguments.dropFirst())
let replacing = arguments.first == "--replace"
if replacing { arguments.removeFirst() }
guard arguments.count == 1 else { fail("Use make install or make update.") }
let files = FileManager.default
let name = "Label Printer Driver Setup.app"
let source = URL(fileURLWithPath: arguments[0])
guard source.lastPathComponent == name else { fail("Unexpected bundle name.") }
let path = environment["INSTALL_DIR"] ?? files.homeDirectoryForCurrentUser.appendingPathComponent("Applications").path
guard path.hasPrefix("/") else { fail("INSTALL_DIR must be an absolute directory path.") }
let directory = URL(fileURLWithPath: path, isDirectory: true)
let destination = directory.appendingPathComponent(name)

/// Only this app, as a real directory, may be replaced, and never while it is open.
func checkReplaceable() throws {
    let values = try destination.resourceValues(forKeys: [.isSymbolicLinkKey, .isDirectoryKey])
    guard values.isSymbolicLink == false, values.isDirectory == true,
          let expected = Bundle(url: source)?.bundleIdentifier,
          Bundle(url: destination)?.bundleIdentifier == expected else {
        throw InstallError("\(destination.path) is not this app. Move it aside before retrying.")
    }
    let installed = destination.resolvingSymlinksInPath().path
    guard !NSWorkspace.shared.runningApplications.contains(where: {
        $0.bundleURL?.resolvingSymlinksInPath().path == installed
    }) else { throw InstallError("Quit the setup app, then retry.") }
}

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

    if replacing {
        // Exchange the two bundles in one operation, so an interruption leaves
        // either the old app or the new one. The old one goes to the Trash.
        try checkReplaceable()
        guard renamex_np(copy.path, destination.path, UInt32(RENAME_SWAP)) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        do { try files.trashItem(at: copy, resultingItemURL: nil) } catch {
            print("Could not move the previous app to the Trash, so it was removed.")
        }
        return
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
