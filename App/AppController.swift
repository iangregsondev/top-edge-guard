import AppKit
import Observation
import Rules

/// Passes events to the rules, and carries out the actions they return.
@Observable
final class AppController {
    private var rules: MouseRules

    var status: Status { rules.status }

    /// Setting this tells the rules what the user chose. They decide what happens next.
    var isEnabled: Bool {
        get { rules.isEnabled }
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
        carryOut(actions)
    }

    func appIsQuitting() {
        send(.quitting)
    }

    private func send(_ event: Event) {
        carryOut(rules.handle(event, at: SuspendingClock().now))
    }

    private func carryOut(_ actions: [Action]) {
        for action in actions {
            switch action {
            case .holdMouse, .letGo: break // This version never holds the mouse.
            case .saveOn: SavedSettings.offReason = nil
            case .saveOff(let reason): SavedSettings.offReason = reason
            case .quit: NSApplication.shared.terminate(nil)
            case .removeMarker: RunningMarker.remove(from: Start.folder)
            }
        }
    }
}
