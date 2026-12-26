/// Why the app is switched off. It stays off until the user chooses Enabled.
///
/// The most important reason comes first, in the same order as `Status`, so `min` picks it.
public enum OffReason: Comparable, Sendable {
    /// macOS stopped the app holding the mouse.
    case stoppedByMacOS
    /// macOS refused to let the app hold the mouse.
    case couldNotStart
    /// The last run didn't end with a normal quit.
    case endedBadly
    /// The user switched it off.
    case chosenByUser

    var status: Status {
        switch self {
        case .stoppedByMacOS: .stoppedByMacOS
        case .couldNotStart: .couldNotStart
        case .endedBadly: .endedBadly
        case .chosenByUser: .off
        }
    }
}
