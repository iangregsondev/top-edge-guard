import AppKit
import Observation
import Rules

/// Passes events to the rules, and carries out the actions they return.
@Observable
final class AppController {
    /// SwiftUI doesn't watch this, because every event would redraw the menu, even if
    /// nothing changed. It watches `status` and `isOn` instead.
    @ObservationIgnored private var rules: MouseRules
    private(set) var status: Status
    private var isOn: Bool
    /// SwiftUI opens and closes the window when this changes.
    var isPermissionWindowOpen = false

    /// Setting this tells the rules what the user chose. They decide what happens next.
    var isEnabled: Bool {
        get { isOn }
        set { send(newValue ? .enabled(MacCheck.run()) : .switchedOff) }
    }

    init(lastRunEndedBadly: Bool) {
        let (rules, actions) = MouseRules.open(
            with: MacCheck.run(),
            mode: SavedSettings.mode,
            offReason: SavedSettings.offReason,
            lastRunEndedBadly: lastRunEndedBadly
        )
        self.rules = rules
        status = rules.status
        isOn = rules.isEnabled
        carryOut(actions)
        Task { await checkRegularly() }
    }

    /// The user chose "Open System Settings" in the permission window.
    func openSystemSettings() {
        Permission.ask()
        Permission.openPage()
    }

    func appIsQuitting() {
        send(.quitting)
    }

    /// Runs until the app closes.
    private func checkRegularly() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(500), clock: .suspending)
            send(.checked(MacCheck.run()))
        }
    }

    private func send(_ event: Event) {
        let actions = rules.handle(event, at: SuspendingClock().now)
        if status != rules.status { status = rules.status }
        if isOn != rules.isEnabled { isOn = rules.isEnabled }
        carryOut(actions)
    }

    private func carryOut(_ actions: [Action]) {
        for action in actions {
            switch action {
            case .holdMouse, .letGo: break // This version never holds the mouse.
            case .showPermissionWindow: isPermissionWindowOpen = true
            case .closePermissionWindow: isPermissionWindowOpen = false
            case .saveOn: SavedSettings.offReason = nil
            case .saveOff(let reason): SavedSettings.offReason = reason
            case .quit: NSApplication.shared.terminate(nil)
            case .removeMarker: RunningMarker.remove(from: Start.folder)
            }
        }
    }
}
