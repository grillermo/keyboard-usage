import XCTest
@testable import KeystatsCore

final class PathsTests: XCTestCase {
    func testDbPathUnderApplicationSupport() {
        XCTAssertTrue(Paths.dbPath.hasSuffix("/Library/Application Support/keystats/keystats.db"))
    }
}
