import AppKit

/// Says why the app can't open. SwiftUI hasn't started yet, so this uses AppKit.
enum OpeningAlert {
    static func show(for failure: OpeningFailure) {
        let alert = NSAlert()
        switch failure {
        case .alreadyRunning:
            alert.messageText = "TopEdgeGuard is already running"
            alert.informativeText = """
                Only one copy can run at a time. To open this one, quit the other copy \
                from its menu bar icon first.
                """
        case .cannotSaveFiles:
            alert.messageText = "TopEdgeGuard couldn't open"
            alert.informativeText = """
                It can't save the files it needs to run safely. Check that your disk \
                isn't full, and that you're allowed to change this folder:

                ~/Library/Application Support/TopEdgeGuard
                """
        }
        // Without a Dock icon, the alert could open behind other windows.
        NSApplication.shared.activate()
        alert.runModal()
    }
}
