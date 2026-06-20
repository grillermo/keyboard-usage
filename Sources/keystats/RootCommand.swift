import ArgumentParser
import Foundation
import KeystatsCore

struct Keystats: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "keystats",
        abstract: "Track macOS modifier-chord usage per app.",
        subcommands: [Daemon.self, Report.self]
    )
}

struct Daemon: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Run the capture daemon.")
    func run() throws { print("daemon: not implemented yet") }
}

struct Report: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Write a CSV usage report.")

    @Option(name: .long, help: "IANA timezone override for date bucketing.")
    var tz: String?

    @Option(name: .long, help: "Window: <N>d or yyyy-MM-dd.")
    var since: String?

    @Option(name: .long, help: "Case-insensitive app-name substring filter.")
    var app: String?

    @Option(name: [.short, .long], help: "Output CSV path.")
    var output: String = "report.csv"

    func run() throws {
        var sinceUtc: Int64?
        if let s = since {
            guard let resolved = resolveSince(s, now: Date()) else {
                throw ValidationError("Could not parse --since '\(s)' (use <N>d or yyyy-MM-dd).")
            }
            sinceUtc = resolved
        }
        try Paths.ensureDataDir()
        let store = try EventStore(path: Paths.dbPath)
        let events = try store.fetch(sinceUtc: sinceUtc, appFilter: app)
        let rows = aggregate(events, overrideTz: tz)
        try renderCSV(rows).write(toFile: output, atomically: true, encoding: .utf8)
        print("Wrote \(rows.count) rows to \(output)")
    }
}
