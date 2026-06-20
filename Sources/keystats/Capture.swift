import CoreGraphics
import Foundation
import KeystatsCore

final class Capture {
    private let onChord: (ChordEvent) -> Void
    private var tap: CFMachPort?

    init(onChord: @escaping (ChordEvent) -> Void) {
        self.onChord = onChord
    }

    func start() -> Bool {
        let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
        let callback: CGEventTapCallBack = { _, _, event, refcon in
            let me = Unmanaged<Capture>.fromOpaque(refcon!).takeUnretainedValue()
            me.handle(event)
            return Unmanaged.passUnretained(event) // passive: never consume
        }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }
        self.tap = tap
        let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), src, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        return true
    }

    private func handle(_ event: CGEvent) {
        let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
        guard let chord = Chord.from(flags: event.flags, keyCode: keyCode) else { return }
        let app = frontmostApp()
        onChord(ChordEvent(
            tsUtc: Int64(Date().timeIntervalSince1970),
            tz: TimeZone.current.identifier,
            bundleId: app.bundleId,
            appName: app.name,
            chord: chord.string))
    }
}
