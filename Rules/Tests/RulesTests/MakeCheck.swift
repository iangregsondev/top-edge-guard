import Rules

/// A check that finds permission and a filled screen, apart from what the test changes.
func makeCheck(
    hasPermission: Bool = true,
    isScreenFilled: Bool = true,
    appInFront: String? = "com.apple.finder"
) -> Check {
    let screen = Screen(frame: Frame(x: 0, y: 0, width: 2560, height: 1440), hasCameraNotch: false)
    let window = AppWindow(frame: screen.frame, owner: "com.microsoft.rdc.macos")
    return Check(
        hasPermission: hasPermission,
        screens: [screen],
        windows: isScreenFilled ? [window] : [],
        appInFront: appInFront
    )
}
