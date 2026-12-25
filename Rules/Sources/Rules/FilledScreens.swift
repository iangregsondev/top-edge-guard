/// A screen connected to the Mac.
public struct Screen: Equatable, Sendable {
    public let frame: Frame
    public let hasCameraNotch: Bool

    public init(frame: Frame, hasCameraNotch: Bool) {
        self.frame = frame
        self.hasCameraNotch = hasCameraNotch
    }
}

/// A window that is on a screen now.
public struct AppWindow: Equatable, Sendable {
    public let frame: Frame
    /// The bundle identifier of the app that owns the window, or `nil` if it's unknown.
    public let owner: String?

    public init(frame: Frame, owner: String?) {
        self.frame = frame
        self.owner = owner
    }
}

/// The screens that one Windows App window covers completely.
public func filledScreens(in screens: [Screen], by windows: [AppWindow]) -> [Screen] {
    screens.filter { screen in
        windows.contains { window in
            window.owner == windowsAppIdentifier && window.covers(screen)
        }
    }
}

extension AppWindow {
    /// Whether this window reaches or passes every edge of the screen.
    fileprivate func covers(_ screen: Screen) -> Bool {
        // In full screen, a window may start below the camera notch.
        let topGap = frame.y - screen.frame.y
        let reachesTop = topGap < 1 || (screen.hasCameraNotch && topGap <= 45)

        // Positions can be fractions of a point, so allow for less than 1 point.
        return reachesTop
            && frame.x - screen.frame.x < 1
            && screen.frame.right - frame.right < 1
            && screen.frame.bottom - frame.bottom < 1
    }
}
