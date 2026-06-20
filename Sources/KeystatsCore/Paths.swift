import Foundation

public enum Paths {
    public static var dataDir: String {
        NSHomeDirectory() + "/Library/Application Support/keystats"
    }
    public static var dbPath: String { dataDir + "/keystats.db" }

    public static func ensureDataDir() throws {
        try FileManager.default.createDirectory(
            atPath: dataDir, withIntermediateDirectories: true)
    }
}
