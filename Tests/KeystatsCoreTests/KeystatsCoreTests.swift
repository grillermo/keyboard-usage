import XCTest
@testable import KeystatsCore

final class KeystatsCoreTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(KeystatsCore.version, "0.1.0")
    }
}
