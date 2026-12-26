import Rules
import SwiftUI

/// Explains why the app needs permission, and says when it has it.
struct PermissionWindow: View {
    static let id = "permission"

    let appName: String
    let controller: AppController

    /// The status also changes when the app is switched off, but then nothing is "all set".
    private var isAllSet: Bool {
        controller.isEnabled && controller.status != .needsPermission
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if isAllSet {
                AllSet(appName: appName)
                HStack {
                    Spacer()
                    Button("Done", action: close)
                        .keyboardShortcut(.defaultAction)
                }
            } else {
                NeedsPermission(appName: appName)
                HStack {
                    Spacer()
                    Button("Not Now", action: close)
                    Button("Open System Settings", action: controller.openSystemSettings)
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        // Without this, SwiftUI cuts long text off instead of using more lines.
        .fixedSize(horizontal: false, vertical: true)
        .padding(24)
        .frame(width: 480)
        // SwiftUI allows one shortcut for each button, so these have their own.
        .background {
            Group {
                Button("Close", action: close).keyboardShortcut(.cancelAction)
                Button("Close", action: close).keyboardShortcut("w")
            }
            .hidden()
        }
        .onChange(of: isAllSet) {
            if isAllSet { sayAllSet() }
        }
        // The red button closes the window without telling the controller.
        .onDisappear { controller.isPermissionWindowOpen = false }
    }

    /// Without a Dock icon, the window could open behind other windows. macOS can ignore
    /// `activate()` while another app is in use, so this also puts the window on top. The
    /// other app then keeps the keyboard, so typing there can't press a button here.
    static func bringToFront() {
        NSApplication.shared.activate()
        NSApplication.shared.windows.first { $0.identifier?.rawValue == id }?.orderFrontRegardless()
    }

    /// The user is probably in System Settings, so VoiceOver has to be told about the change.
    private func sayAllSet() {
        var words = AttributedString("You're all set")
        words.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(words).post()
    }

    private func close() {
        controller.isPermissionWindowOpen = false
    }
}

private struct NeedsPermission: View {
    let appName: String

    var body: some View {
        Text("\(appName) needs your permission")
            .font(.title2.bold())

        Text("""
            To stop the cursor before it reaches the top of the screen, it has to change \
            mouse movements. macOS only allows that with your permission.
            """)

        VStack(alignment: .leading, spacing: 6) {
            does("Changes mouse movements, only while Windows App fills a screen")
            does("Checks where windows are, to see if Windows App fills a screen")
            never("Never reads what you type or click")
            never("Never looks at what's in your windows")
        }

        // This is the page's name in English on macOS 27. Other versions may differ.
        Text("""
            In System Settings, switch on \(appName) under "Device Control and Data Access". \
            macOS warns that this lets apps do much more, such as monitor your keyboard. \
            \(appName) doesn't.
            """)

        Text("""
            macOS may also show its own message. Choosing "Deny" there only closes it, \
            so you can still switch on \(appName).
            """)

        Text("Waiting for permission…")
            .foregroundStyle(.secondary)
    }

    private func does(_ text: String) -> some View {
        line(text, symbol: "checkmark", color: .green)
    }

    private func never(_ text: String) -> some View {
        line(text, symbol: "xmark", color: .red)
    }

    private func line(_ text: String, symbol: String, color: Color) -> some View {
        HStack(alignment: .firstTextBaseline) {
            // The words already say it, so VoiceOver skips the symbol.
            Image(systemName: symbol)
                .foregroundStyle(color)
                .frame(width: 16)
                .accessibilityHidden(true)
            Text(text)
        }
    }
}

private struct AllSet: View {
    let appName: String

    var body: some View {
        Text("You're all set")
            .font(.title2.bold())

        Text("""
            \(appName) can now stop the cursor before it reaches the top of the screen. \
            You can switch it off at any time from the menu bar.
            """)
    }
}
