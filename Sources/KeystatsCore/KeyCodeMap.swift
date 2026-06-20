import CoreGraphics

enum KeyCodeMap {
    /// Keycodes that are themselves modifier keys — a chord cannot be one of these.
    static let modifierKeyCodes: Set<CGKeyCode> = [54, 55, 56, 57, 58, 59, 60, 61, 62, 63]

    /// US-layout base symbols (shift-independent). Unknowns fall back to "key<N>".
    static let names: [CGKeyCode: String] = [
        0: "a", 1: "s", 2: "d", 3: "f", 4: "h", 5: "g", 6: "z", 7: "x", 8: "c", 9: "v",
        11: "b", 12: "q", 13: "w", 14: "e", 15: "r", 16: "y", 17: "t",
        18: "1", 19: "2", 20: "3", 21: "4", 22: "6", 23: "5", 25: "9", 26: "7",
        28: "8", 29: "0", 24: "=", 27: "-", 30: "]", 33: "[", 39: "'", 41: ";",
        42: "\\", 43: ",", 44: "/", 45: "n", 46: "m", 47: ".", 50: "`",
        31: "o", 32: "u", 34: "i", 35: "p", 37: "l", 38: "j", 40: "k",
        36: "return", 48: "tab", 49: "space", 51: "delete", 53: "escape",
        76: "enter", 117: "fwddelete",
        123: "left", 124: "right", 125: "down", 126: "up",
        116: "pageup", 121: "pagedown", 115: "home", 119: "end",
        122: "f1", 120: "f2", 99: "f3", 118: "f4", 96: "f5", 97: "f6",
        98: "f7", 100: "f8", 101: "f9", 109: "f10", 103: "f11", 111: "f12",
    ]

    static func name(for keyCode: CGKeyCode) -> String {
        names[keyCode] ?? "key\(keyCode)"
    }
}
