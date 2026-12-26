import AppKit

/// SwiftUI doesn't say when the app is about to quit, so this uses AppKit.
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Only a normal quit gets here, including when the Mac restarts, shuts down or logs out.
    func applicationWillTerminate(_ notification: Notification) {
        RunningMarker.remove(from: Start.folder)
    }
}
