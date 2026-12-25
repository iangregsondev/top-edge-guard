import Rules
import SwiftUI

@main
struct TopEdgeGuardApp: App {
    /// "TopEdgeGuard Dev" or "TopEdgeGuard", from `PRODUCT_NAME` in `Config/`.
    private let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "TopEdgeGuard"

    var body: some Scene {
        MenuBarExtra {
            AppMenu(appName: name)
        } label: {
            // A temporary icon, until the app has its own. VoiceOver reads the label.
            Image(systemName: "menubar.rectangle")
                .accessibilityLabel(name)
        }
    }
}
