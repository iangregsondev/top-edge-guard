import Rules
import SwiftUI

/// The menu that opens from the menu bar icon.
struct AppMenu: View {
    let appName: String
    @Bindable var controller: AppController
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Text(controller.status.rawValue)

        if controller.status == .needsPermission {
            Button("Give Permission…") {
                controller.isPermissionWindowOpen = true
                // The window may already be open but minimised, or behind others.
                openWindow(id: PermissionWindow.id)
                PermissionWindow.bringToFront()
            }
        }

        Divider()

        Toggle("Enabled", isOn: $controller.isEnabled)

        Divider()

        Button("Quit \(appName)") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
