import AppKit
// Swift 6 rejects Apple's `kAXTrustedCheckOptionPrompt` without this, although it never changes.
@preconcurrency import ApplicationServices

/// Gets the user to the place where they can give permission.
enum Permission {
    /// Makes macOS show its own message, and adds the app to the list in System Settings.
    ///
    /// Only call this when the user chooses "Open System Settings". `MacCheck` looks at the
    /// permission without asking.
    static func ask() {
        _ = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary)
    }

    /// Opens "Device Control and Data Access", which the link still calls "Accessibility".
    static func openPage() {
        // Apple doesn't document this link, so check it by hand on each new version of macOS.
        let link = "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility"
        if let page = URL(string: link) { NSWorkspace.shared.open(page) }
    }
}
