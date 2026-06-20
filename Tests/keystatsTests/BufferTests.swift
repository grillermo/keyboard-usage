import XCTest
import KeystatsCore
@testable import keystats

final class BufferTests: XCTestCase {
    func event() -> ChordEvent {
        ChordEvent(tsUtc: 1, tz: "UTC", bundleId: "a", appName: "A", chord: "cmd+v")
    }

    func testFlushesAtThreshold() {
        var flushed: [[ChordEvent]] = []
        let buf = FlushBuffer(threshold: 2) { flushed.append($0) }
        buf.add(event())
        XCTAssertEqual(flushed.count, 0)
        buf.add(event())
        XCTAssertEqual(flushed.count, 1)
        XCTAssertEqual(flushed.first?.count, 2)
    }

    func testDrainFlushesRemainder() {
        var flushed: [[ChordEvent]] = []
        let buf = FlushBuffer(threshold: 10) { flushed.append($0) }
        buf.add(event())
        buf.drain()
        XCTAssertEqual(flushed.first?.count, 1)
    }
}
