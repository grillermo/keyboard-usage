import AppKit

func frontmostApp() -> (bundleId: String, name: String) {
    guard let app = NSWorkspace.shared.frontmostApplication else {
        return ("unknown", "unknown")
    }
    return (app.bundleIdentifier ?? "unknown", app.localizedName ?? "unknown")
}
