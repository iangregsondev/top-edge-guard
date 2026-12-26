/// The user's choice of when a filled screen is guarded.
///
/// The text is saved on people's Macs, so never change it.
public enum Mode: String, Sendable {
    /// "Always, even if I'm using another app"
    case always = "always"
    /// "Only while I'm using it"
    case onlyWhileUsing = "onlyWhileUsing"

    /// Reads the saved text. A new install has none, and starts with `always`, as does
    /// text that this version doesn't know.
    public init(saved text: String?) {
        self = text.flatMap(Self.init(rawValue:)) ?? .always
    }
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
