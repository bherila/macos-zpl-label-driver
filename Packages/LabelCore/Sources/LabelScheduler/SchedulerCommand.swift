import Foundation

/// Runs one CUPS administration tool against one local scheduler. No shell, no
/// inherited environment and no elevation: the caller already has the rights
/// these tools need, or they fail.
struct SchedulerCommand {
    enum Result: Equatable {
        case succeeded
        /// The tool ran to its end and reported a failure.
        case refused
        /// It never ran, so it had no effect.
        case notStarted
        /// It was stopped, so a request it sent may still take effect.
        case interrupted
    }

    let socketPath: String
    var timeout: TimeInterval = 30

    func run(_ tool: String, _ arguments: [String]) -> Result {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/" + tool)
        process.arguments = ["-h", socketPath] + arguments
        process.environment = ["LC_ALL": "C", "PATH": "/usr/bin:/bin:/usr/sbin:/sbin"]
        process.currentDirectoryURL = URL(fileURLWithPath: "/")
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        let ended = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in ended.signal() }
        do { try process.run() } catch { return .notStarted }
        guard ended.wait(timeout: .now() + timeout) == .success else {
            kill(process.processIdentifier, SIGKILL)
            ended.wait()
            return .interrupted
        }
        guard process.terminationReason == .exit else { return .interrupted }
        return process.terminationStatus == 0 ? .succeeded : .refused
    }
}
