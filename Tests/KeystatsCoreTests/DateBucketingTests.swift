import XCTest
@testable import KeystatsCore

final class DateBucketingTests: XCTestCase {
    // 2026-06-19 02:00:00 UTC. In Mexico City (UTC-6) this is 2026-06-18 20:00.
    let ts: Int64 = 1_781_661_600

    func testBucketsInGivenTimezone() {
        XCTAssertEqual(localDate(tsUtc: ts, tz: "America/Mexico_City"), "2026-06-18")
    }

    func testBucketsInUTC() {
        XCTAssertEqual(localDate(tsUtc: ts, tz: "UTC"), "2026-06-19")
    }

    func testInvalidTimezoneFallsBackToUTC() {
        XCTAssertEqual(localDate(tsUtc: ts, tz: "Not/AZone"), "2026-06-19")
    }
}
