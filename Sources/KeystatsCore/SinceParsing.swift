import Foundation

public func resolveSince(_ s: String, now: Date) -> Int64? {
    if s.hasSuffix("d"), let days = Int(s.dropLast()) {
        return Int64(now.timeIntervalSince1970) - Int64(days) * 86_400
    }
    let fmt = DateFormatter()
    fmt.calendar = Calendar(identifier: .gregorian)
    fmt.timeZone = TimeZone(identifier: "UTC")
    fmt.dateFormat = "yyyy-MM-dd"
    if let d = fmt.date(from: s) {
        return Int64(d.timeIntervalSince1970)
    }
    return nil
}
