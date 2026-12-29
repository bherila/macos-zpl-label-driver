import LabelCore

/// Which program a printer description tells the scheduler to run.
public enum PrinterDescriptionProgram {
    /// The one absolute path the description names, or nil when it names none,
    /// different ones, or something this cannot account for. Never a guess: the answer
    /// decides whether a queue may be completed or removed.
    public static func path(in description: [UInt8]) -> AbsolutePath? {
        var found: AbsolutePath?
        for line in description.split(whereSeparator: { $0 == 0x0a || $0 == 0x0d }) {
            let text = String(decoding: line, as: UTF8.self)
            let keyword = text.prefix { $0 != ":" && !$0.isWhitespace }.lowercased()
            // Every keyword that adds a program or pulls in another file.
            guard keyword.hasPrefix("*cups"), keyword.contains("filter") || keyword == "*cupsportmonitor"
                    || keyword == "*cupscommands" else {
                if keyword == "*include" { return nil }
                continue
            }
            // *cupsFilter: "source cost program"
            // *cupsFilter2: "source destination cost program"
            let fieldCount = ["*cupsfilter": 3, "*cupsfilter2": 4][keyword]
            let quoted = text.split(separator: "\"", omittingEmptySubsequences: false)
            guard let fieldCount, quoted.count == 3 else { return nil }
            let fields = quoted[1].split(whereSeparator: \.isWhitespace)
            guard fields.count == fieldCount, let program = try? AbsolutePath(String(fields[fieldCount - 1]))
            else { return nil }
            guard found == nil || found == program else { return nil }
            found = program
        }
        return found
    }
}
