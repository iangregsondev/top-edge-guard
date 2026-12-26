import Rules
import SwiftUI

@main
enum Start {
    /// Both copies use this folder, so they share the lock.
    static let folder = URL.applicationSupportDirectory.appending(path: "TopEdgeGuard")
    private(set) static var lastRunEndedBadly = false

    /// Takes the lock before SwiftUI starts, so a second copy never shows an icon or
    /// touches the marker.
    static func main() {
        do {
            try RunningLock.take(in: folder)
            lastRunEndedBadly = try RunningMarker.leave(in: folder)
        } catch {
            OpeningAlert.show(for: error)
            return
        }
        TopEdgeGuardApp.main()
    }
}

struct TopEdgeGuardApp: App {
    /// "TopEdgeGuard Dev" or "TopEdgeGuard", from `PRODUCT_NAME` in `Config/`.
    private let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "TopEdgeGuard"
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow

    var body: some Scene {
        MenuBarExtra {
            AppMenu(appName: name, controller: delegate.controller)
        } label: {
            // A temporary icon, until the app has its own. VoiceOver reads the label.
            Image(systemName: "menubar.rectangle")
                .accessibilityLabel(name)
        }
        // The rules can ask for the window before SwiftUI starts, so look at the first value too.
        .onChange(of: delegate.controller.isPermissionWindowOpen, initial: true) { _, isOpen in
            if isOpen {
                openWindow(id: PermissionWindow.id)
                PermissionWindow.bringToFront()
            } else {
                dismissWindow(id: PermissionWindow.id)
            }
        }

        Window(name, id: PermissionWindow.id) {
            PermissionWindow(appName: name, controller: delegate.controller)
        }
        .windowResizability(.contentSize)
        // Only the rules and "Give Permission…" open this window, never SwiftUI by itself.
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
    }
}
