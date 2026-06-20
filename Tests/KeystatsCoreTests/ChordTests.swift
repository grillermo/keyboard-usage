import CoreGraphics
import XCTest
@testable import KeystatsCore

final class ChordTests: XCTestCase {
    // keyCode 9 == 'v' on US layout
    func testCmdV() {
        let c = Chord.from(flags: .maskCommand, keyCode: 9)
        XCTAssertEqual(c?.string, "cmd+v")
    }

    func testCmdShiftV_canonicalOrder() {
        let c = Chord.from(flags: [.maskCommand, .maskShift], keyCode: 9)
        XCTAssertEqual(c?.string, "shift+cmd+v")
    }

    func testFullOrder() {
        let c = Chord.from(
            flags: [.maskControl, .maskAlternate, .maskShift, .maskCommand, .maskSecondaryFn],
            keyCode: 9)
        XCTAssertEqual(c?.string, "fn+ctrl+opt+shift+cmd+v")
    }

    func testNoModifierReturnsNil() {
        XCTAssertNil(Chord.from(flags: [], keyCode: 9))
    }

    func testModifierKeyAloneReturnsNil() {
        // keyCode 55 == left Command key
        XCTAssertNil(Chord.from(flags: .maskCommand, keyCode: 55))
    }

    func testUnknownKeyCodeFallsBack() {
        let c = Chord.from(flags: .maskCommand, keyCode: 999)
        XCTAssertEqual(c?.string, "cmd+key999")
    }
}
