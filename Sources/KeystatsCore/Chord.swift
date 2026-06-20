import CoreGraphics

public struct Chord: Equatable {
    public let string: String

    /// Returns a chord only when a modifier is held and the key is not itself
    /// a modifier; otherwise nil. Modifiers emitted as fn+ctrl+opt+shift+cmd.
    public static func from(flags: CGEventFlags, keyCode: CGKeyCode) -> Chord? {
        if KeyCodeMap.modifierKeyCodes.contains(keyCode) { return nil }

        var parts: [String] = []
        if flags.contains(.maskSecondaryFn) { parts.append("fn") }
        if flags.contains(.maskControl)     { parts.append("ctrl") }
        if flags.contains(.maskAlternate)   { parts.append("opt") }
        if flags.contains(.maskShift)       { parts.append("shift") }
        if flags.contains(.maskCommand)     { parts.append("cmd") }

        guard !parts.isEmpty else { return nil }

        parts.append(KeyCodeMap.name(for: keyCode))
        return Chord(string: parts.joined(separator: "+"))
    }
}
