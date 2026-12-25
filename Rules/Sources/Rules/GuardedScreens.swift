/// The user's choice of when a filled screen is guarded.
public enum Mode: Sendable {
    /// "Always, even if I'm using another app"
    case always
    /// "Only while I'm using it"
    case onlyWhileUsing
}

/// The filled screens that are guarded at the moment.
///
/// `appInFront` is the bundle identifier of the app in front, or `nil` if it's unknown.
public func guardedScreens(from filledScreens: [Screen], mode: Mode, appInFront: String?) -> [Screen] {
    switch mode {
    case .always: filledScreens
    case .onlyWhileUsing: appInFront == windowsAppIdentifier ? filledScreens : []
    }
}
