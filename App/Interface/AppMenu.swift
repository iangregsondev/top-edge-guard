import Rules
import SwiftUI

/// The menu that opens from the menu bar icon.
struct AppMenu: View {
    let appName: String
    @Bindable var controller: AppController

    var body: some View {
        Text(controller.status.rawValue)

        Divider()

        Toggle("Enabled", isOn: $controller.isEnabled)

        Divider()

        Button("Quit \(appName)") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
