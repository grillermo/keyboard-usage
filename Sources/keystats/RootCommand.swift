import ApplicationServices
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

    func run() throws {
        guard AXIsProcessTrustedWithOptions(
            ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        ) else {
            print("Accessibility permission required. Grant it in System Settings > "
                + "Privacy & Security > Accessibility, then re-run.")
            throw ExitCode(1)
        }

        try Paths.ensureDataDir()
        let store = try EventStore(path: Paths.dbPath)
        let buffer = FlushBuffer(threshold: 50) { events in
            do { try store.insert(events) }
            catch { FileHandle.standardError.write(Data("insert failed: \(error)\n".utf8)) }
        }

        // Flush remaining buffer every 30s so low-volume periods still persist.
        let timer = Timer(timeInterval: 30, repeats: true) { _ in buffer.drain() }
        RunLoop.current.add(timer, forMode: .common)

        let capture = Capture { event in buffer.add(event) }
        guard capture.start() else {
            print("Failed to create event tap.")
            throw ExitCode(1)
        }
        print("keystats daemon running. DB: \(Paths.dbPath)")
        CFRunLoopRun()
    }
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
