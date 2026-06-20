public struct ChordEvent: Equatable {
    public let tsUtc: Int64
    public let tz: String
    public let bundleId: String
    public let appName: String
    public let chord: String

    public init(tsUtc: Int64, tz: String, bundleId: String, appName: String, chord: String) {
        self.tsUtc = tsUtc
        self.tz = tz
        self.bundleId = bundleId
        self.appName = appName
        self.chord = chord
    }
}
