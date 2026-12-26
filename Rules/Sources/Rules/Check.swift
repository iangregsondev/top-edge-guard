/// What the app found when it checked the Mac, all at the same moment.
public struct Check: Equatable, Sendable {
    public let hasPermission: Bool
    /// Every screen connected to the Mac.
    public let screens: [Screen]
    public let windows: [AppWindow]
    /// The bundle identifier of the app in front, or `nil` if it's unknown.
    public let appInFront: String?

    public init(hasPermission: Bool, screens: [Screen], windows: [AppWindow], appInFront: String?) {
        self.hasPermission = hasPermission
        self.screens = screens
        self.windows = windows
        self.appInFront = appInFront
    }
}
