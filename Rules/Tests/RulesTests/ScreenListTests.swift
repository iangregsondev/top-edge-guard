import Rules
import Testing

private let left = Screen(frame: Frame(x: 0, y: 0, width: 2560, height: 1440), hasCameraNotch: false)
private let right = Screen(frame: Frame(x: 2560, y: 0, width: 1920, height: 1080), hasCameraNotch: false)

/// A check that finds both screens, unless the test says otherwise, and Windows App filling the ones in `filled`.
private func makeCheck(
    screens: [Screen] = [left, right],
    filled: [Screen],
    hasPermission: Bool = true,
    appInFront: String = "com.apple.finder"
) -> Check {
    Check(
        hasPermission: hasPermission,
        screens: screens,
        windows: filled.map { AppWindow(frame: $0.frame, owner: "com.microsoft.rdc.macos") },
        appInFront: appInFront
    )
}

@Test("When one of two guarded screens is no longer filled, only the other stays guarded")
func guardsOneScreenLess() {
    var (rules, _) = MouseRules.open(with: makeCheck(filled: [left, right]), mode: .always)
    #expect(rules.guardedScreens == [left, right])
    #expect(rules.allScreens == [left, right])

    let actions = rules.handle(.checked(makeCheck(filled: [right])), at: .now)

    #expect(actions.isEmpty)
    #expect(rules.guardedScreens == [right])
    #expect(rules.allScreens == [left, right])
}

@Test("While something else stops the app holding the mouse, no filled screen counts as guarded", arguments: [
    makeCheck(filled: [left], hasPermission: false),
    makeCheck(filled: [left], appInFront: "com.apple.systempreferences"),
])
func guardsNothingWhileNotHolding(check: Check) {
    var (rules, _) = MouseRules.open(with: makeCheck(filled: [left]), mode: .always)

    _ = rules.handle(.checked(check), at: .now)

    #expect(rules.guardedScreens.isEmpty)
    #expect(rules.allScreens == [left, right])
}

@Test("When a screen is plugged in, the next check adds it to both lists")
func addsANewScreen() {
    var (rules, _) = MouseRules.open(with: makeCheck(screens: [left], filled: [left]), mode: .always)
    #expect(rules.guardedScreens == [left])
    #expect(rules.allScreens == [left])

    let actions = rules.handle(.checked(makeCheck(filled: [left, right])), at: .now)

    #expect(actions.isEmpty)
    #expect(rules.guardedScreens == [left, right])
    #expect(rules.allScreens == [left, right])
}
