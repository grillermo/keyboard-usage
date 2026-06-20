import ArgumentParser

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
    func run() throws { print("report: not implemented yet") }
}
