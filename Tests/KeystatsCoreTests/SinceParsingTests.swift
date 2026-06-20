import XCTest
@testable import KeystatsCore

final class SinceParsingTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_781_834_400) // 2026-06-19 02:00 UTC

    func testRelativeDays() {
        XCTAssertEqual(resolveSince("7d", now: now), 1_781_834_400 - 7 * 86_400)
    }

    func testISODate() {
        // 2026-06-01 00:00:00 UTC
        XCTAssertEqual(resolveSince("2026-06-01", now: now), 1_780_272_000)
    }

    func testGarbageReturnsNil() {
        XCTAssertNil(resolveSince("banana", now: now))
    }
}
