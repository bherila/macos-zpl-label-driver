import Foundation
import LabelInstaller

/// Run as root by the test queue's package, and by an administrator to uninstall. It prints to no printer.
func message(for failure: QueueInstaller.Failure) -> String {
    switch failure {
    case .needsAdministrator: "This needs administrator rights. Run it with sudo."
    case .alreadyInstalled: "The label test queue is already installed. Uninstall it first."
    case let .payloadUnusable(why): "The package is damaged: \(why). Nothing was installed."
    case let .notInstalled(why): "Nothing was installed (\(why))."
    case .busy: "Another install or uninstall is running. Try again when it has finished."
    case .jobsOutstanding: "The label test queue still has jobs. Cancel them, then uninstall again."
    case let .needsManualCheck(why): "Stopped: \(why). The rest was left as it is, so that you can look at it."
    }
}

let arguments = CommandLine.arguments.dropFirst()
do {
    switch (arguments.first, arguments.count) {
    case ("install", 2):
        let name = try QueueInstaller().install(from: URL(fileURLWithPath: arguments.last!))
        print("Installed the queue \(name). It discards every job.")
    case ("uninstall", 1):
        try QueueInstaller().uninstall()
        print("The label test queue and its files are removed.")
    default:
        FileHandle.standardError.write(Data("usage: \(QueueInstaller.toolName) uninstall\n".utf8))
        exit(2)
    }
} catch {
    let text = (error as? QueueInstaller.Failure).map(message) ?? "Failed: \(error)"
    FileHandle.standardError.write(Data((text + "\n").utf8))
    exit(1)
}
