import Foundation

public func localDate(tsUtc: Int64, tz: String) -> String {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: tz) ?? TimeZone(identifier: "UTC")!
    let date = Date(timeIntervalSince1970: TimeInterval(tsUtc))
    let c = cal.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
}
