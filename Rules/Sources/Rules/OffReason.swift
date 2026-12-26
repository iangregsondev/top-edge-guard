/// Why the app is switched off. It stays off until the user chooses Enabled.
///
/// The most important reason comes first, in the same order as `Status`, so `min` picks it.
public enum OffReason: CaseIterable, Comparable, Sendable {
    /// macOS stopped the app holding the mouse.
    case stoppedByMacOS
    /// macOS refused to let the app hold the mouse.
    case couldNotStart
    /// The last run didn't end with a normal quit, or it did after a problem whose reason
    /// was lost. The marker can't tell which.
    case endedBadly
    /// The user switched it off.
    case chosenByUser

    /// Reads the saved text. Nothing saved gives `nil`, which means the app is on.
    ///
    /// Text that this version doesn't know still means off, so the app never switches
    /// itself back on after a problem.
    public init?(saved text: String?) {
        guard let text else { return nil }
        self = Self.allCases.first { $0.savedText == text } ?? .chosenByUser
    }

    /// The text is saved on people's Macs, so never change it.
    ///
    /// This isn't a raw value, because Swift would then stop working out the order for `min`.
    public var savedText: String {
        switch self {
        case .stoppedByMacOS: "stoppedByMacOS"
        case .couldNotStart: "couldNotStart"
        case .endedBadly: "endedBadly"
        case .chosenByUser: "chosenByUser"
        }
    }

    /// Whether something went wrong, instead of the user switching the app off.
    var isProblem: Bool {
        switch self {
        case .stoppedByMacOS, .couldNotStart, .endedBadly: true
        case .chosenByUser: false
        }
    }

    var status: Status {
        switch self {
        case .stoppedByMacOS: .stoppedByMacOS
        case .couldNotStart: .couldNotStart
        case .endedBadly: .endedBadly
        case .chosenByUser: .off
        }
    }
}
