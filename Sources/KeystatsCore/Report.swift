public struct ReportRow: Equatable {
    public let app: String
    public let chord: String
    public let date: String
    public let count: Int
    public init(app: String, chord: String, date: String, count: Int) {
        self.app = app; self.chord = chord; self.date = date; self.count = count
    }
}

public func aggregate(_ events: [ChordEvent], overrideTz: String?) -> [ReportRow] {
    var counts: [String: (app: String, chord: String, date: String, count: Int)] = [:]
    for e in events {
        let date = localDate(tsUtc: e.tsUtc, tz: overrideTz ?? e.tz)
        let key = "\(e.appName)\u{1}\(e.chord)\u{1}\(date)"
        if var v = counts[key] { v.count += 1; counts[key] = v }
        else { counts[key] = (e.appName, e.chord, date, 1) }
    }
    return counts.values
        .map { ReportRow(app: $0.app, chord: $0.chord, date: $0.date, count: $0.count) }
        .sorted {
            if $0.count != $1.count { return $0.count > $1.count }
            if $0.app != $1.app { return $0.app < $1.app }
            if $0.chord != $1.chord { return $0.chord < $1.chord }
            return $0.date < $1.date
        }
}

public func renderCSV(_ rows: [ReportRow]) -> String {
    func esc(_ s: String) -> String {
        (s.contains(",") || s.contains("\"") || s.contains("\n"))
            ? "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
            : s
    }
    var out = "app,chord,date,count\n"
    for r in rows {
        out += "\(esc(r.app)),\(esc(r.chord)),\(r.date),\(r.count)\n"
    }
    return out
}
