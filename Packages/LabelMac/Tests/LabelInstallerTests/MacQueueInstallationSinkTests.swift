import Foundation
import LabelCore
import LabelMac
import LabelInstaller
import XCTest

/// Installs for real, as root, in /Library/Printers with the system's scheduler, so it runs only
/// from scripts/test-scheduler-queue.sh on a throwaway GitHub-hosted VM. The queue discards its jobs.
final class MacQueueInstallationSinkTests: XCTestCase {
    private func ask(_ tool: String, _ arguments: String...) throws -> String {
        let process = Process(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: tool)
        process.arguments = arguments
        process.environment = ["LC_ALL": "C"]
        process.standardOutput = output
        process.standardError = output
        try process.run()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(decoding: data, as: UTF8.self)
    }

    private func surroundings() throws -> [String] {
        [try ask("/usr/bin/lpstat", "-v", "-d"), try ask("/usr/bin/find", "/Library/Printers", "-ls")
            .replacingOccurrences(of: #"(?m)^.*? /Library/Printers\n"#, with: "", options: .regularExpression)]
    }

    func testInstallAndUninstallOnThisMac() throws {
        guard ProcessInfo.processInfo.environment["LABEL_TEST_SCHEDULER"] != nil else {
            throw XCTSkip("needs scripts/test-scheduler-queue.sh")
        }
        // The package will provide the lock's folder; until then this test does.
        let coordination = "/Library/Printers/LabelPrinterDriver-Coordination"
        try FileManager.default.createDirectory(
            atPath: coordination, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        XCTAssertEqual(chown(coordination, 0, 0), 0)
        defer { try? FileManager.default.removeItem(atPath: coordination) }
        let coordinator = QueueInstallationCoordinator(lock: MacQueueInstallationLock())
        // The first claim makes the lock file, which stays.
        try MacQueueInstallationLock().withExclusiveAccess {}
        let before = try surroundings()

        let root = "/Library/Printers/LabelPrinterDriver-Test"
        let filter = try Data(contentsOf: URL(fileURLWithPath: "/usr/bin/true"))
        let description = Data("""
        *PPD-Adobe: "4.3"
        *FormatVersion: "4.3"
        *FileVersion: "1.0"
        *LanguageVersion: English
        *LanguageEncoding: ISOLatin1
        *PCFileName: "LABEL.PPD"
        *Manufacturer: "Label"
        *Product: "(Label)"
        *ModelName: "Label Test"
        *ShortNickName: "Label Test"
        *NickName: "Label Test"
        *PSVersion: "(3010.000) 0"
        *LanguageLevel: "3"
        *ColorDevice: False
        *DefaultColorSpace: Gray
        *FileSystem: False
        *cupsVersion: 2.3
        *cupsFilter: "application/pdf 0 \(root)/filter"
        *OpenUI *PageSize/Media Size: PickOne
        *OrderDependency: 10 AnySetup *PageSize
        *DefaultPageSize: w288h432
        *PageSize w288h432/4x6: "<</PageSize[288 432]>>setpagedevice"
        *CloseUI: *PageSize
        *OpenUI *PageRegion/Media Size: PickOne
        *OrderDependency: 10 AnySetup *PageRegion
        *DefaultPageRegion: w288h432
        *PageRegion w288h432/4x6: "<</PageSize[288 432]>>setpagedevice"
        *CloseUI: *PageRegion
        *DefaultImageableArea: w288h432
        *ImageableArea w288h432/4x6: "0 0 288 432"
        *DefaultPaperDimension: w288h432
        *PaperDimension w288h432/4x6: "288 432"

        """.utf8)
        let name = try FreshQueueName(prefix: "LabelTest")
        let intent = try installationIntent(root: root, queue: name.queue, filter: filter, description: description)
        var sink = try MacQueueInstallationSink(
            installing: intent, named: name, displayName: "Label Test", filter: filter, printerDescription: description)

        let outcome = try coordinator.install(intent, using: &sink)
        XCTAssertTrue(outcome.isCompleted, "\(outcome)")
        // lpstat leaves out the "file:" of a file address.
        XCTAssertTrue(try ask("/usr/bin/lpstat", "-v").contains("device for \(name.queue.name): ///dev/null"))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: root).sorted(),
                       ["OWNERSHIP", "filter", "label.ppd"])

        var later = try MacQueueInstallationSink(managing: intent)
        guard case .rolledBack = try coordinator.recover(
            intent, transactionID: outcome.record.transactionID, authority: .recordValidated, using: &later)
        else { return XCTFail("not removed") }
        XCTAssertEqual(try surroundings(), before)
    }
}
