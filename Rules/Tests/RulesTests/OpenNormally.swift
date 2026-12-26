import Rules

extension MouseRules {
    /// Opens the app switched on, after a normal quit. Most tests start this way.
    static func open(with check: Check, mode: Mode) -> (rules: MouseRules, actions: [Action]) {
        open(with: check, mode: mode, offReason: nil, lastRunEndedBadly: false)
    }
}
