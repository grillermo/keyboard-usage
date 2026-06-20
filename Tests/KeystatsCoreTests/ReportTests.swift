import XCTest
@testable import KeystatsCore

final class ReportTests: XCTestCase {
    // All at 2026-06-19 02:00 UTC == 2026-06-18 in Mexico City.
    let ts: Int64 = 1_781_834_400

    func makeEvent(_ chord: String, _ app: String, tz: String = "America/Mexico_City") -> ChordEvent {
        ChordEvent(tsUtc: ts, tz: tz, bundleId: "id.\(app)", appName: app, chord: chord)
    }

    func testAggregatesAndSortsByCountDesc() {
        let events = [
            makeEvent("cmd+v", "Chrome"),
            makeEvent("cmd+v", "Chrome"),
            makeEvent("cmd+t", "Chrome"),
        ]
        let rows = aggregate(events, overrideTz: nil)
        XCTAssertEqual(rows, [
            ReportRow(app: "Chrome", chord: "cmd+v", date: "2026-06-18", count: 2),
            ReportRow(app: "Chrome", chord: "cmd+t", date: "2026-06-18", count: 1),
        ])
    }

    func testOverrideTzRebuckets() {
        let rows = aggregate([makeEvent("cmd+v", "Chrome")], overrideTz: "UTC")
        XCTAssertEqual(rows.first?.date, "2026-06-19")
    }

    func testRenderCSV() {
        let rows = [ReportRow(app: "Chrome", chord: "cmd+v", date: "2026-06-18", count: 2)]
        XCTAssertEqual(renderCSV(rows), "app,chord,date,count\nChrome,cmd+v,2026-06-18,2\n")
    }
}
