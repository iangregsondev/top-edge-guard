import SwiftUI

/// The menu that opens from the menu bar icon.
struct AppMenu: View {
    let appName: String

    var body: some View {
        Button("Quit \(appName)") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
