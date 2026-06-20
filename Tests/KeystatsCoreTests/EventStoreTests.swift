import Foundation
import XCTest
@testable import KeystatsCore

final class EventStoreTests: XCTestCase {
    func tempPath() -> String {
        NSTemporaryDirectory() + "keystats-test-\(UUID().uuidString).db"
    }

    func testInsertAndFetchRoundTrip() throws {
        let store = try EventStore(path: tempPath())
        let e = ChordEvent(tsUtc: 100, tz: "UTC", bundleId: "com.google.Chrome",
                           appName: "Chrome", chord: "cmd+v")
        try store.insert([e])
        let got = try store.fetch(sinceUtc: nil, appFilter: nil)
        XCTAssertEqual(got, [e])
    }

    func testSinceFilter() throws {
        let store = try EventStore(path: tempPath())
        try store.insert([
            ChordEvent(tsUtc: 100, tz: "UTC", bundleId: "a", appName: "A", chord: "cmd+v"),
            ChordEvent(tsUtc: 300, tz: "UTC", bundleId: "b", appName: "B", chord: "cmd+t"),
        ])
        let got = try store.fetch(sinceUtc: 200, appFilter: nil)
        XCTAssertEqual(got.map(\.chord), ["cmd+t"])
    }

    func testAppFilterCaseInsensitiveSubstring() throws {
        let store = try EventStore(path: tempPath())
        try store.insert([
            ChordEvent(tsUtc: 100, tz: "UTC", bundleId: "a", appName: "Chrome", chord: "cmd+v"),
            ChordEvent(tsUtc: 200, tz: "UTC", bundleId: "b", appName: "iTerm2", chord: "cmd+t"),
        ])
        let got = try store.fetch(sinceUtc: nil, appFilter: "chrome")
        XCTAssertEqual(got.map(\.appName), ["Chrome"])
    }
}
