import Rules
import Testing

@Test("The app lets go once there's a reason not to hold the mouse", arguments: [
    (check: makeCheck(isScreenFilled: false), status: "On: waiting for Windows App to fill a screen"),
    (check: makeCheck(appInFront: "com.apple.systempreferences"), status: "On: paused while System Settings is in front"),
])
func letsGo(check: Check, status: String) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)

    let actions = rules.handle(.checked(check), at: .now)

    #expect(actions == [.letGo])
    #expect(rules.status.rawValue == status)
}

@Test("After letting go, the app holds the mouse again once a screen is guarded")
func holdsAgain() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.checked(makeCheck(appInFront: "com.apple.systempreferences")), at: .now)

    let actions = rules.handle(.checked(makeCheck()), at: .now)

    #expect(actions == [.holdMouse])
    #expect(rules.status.rawValue == "On: keeping the menu bar hidden")
}

@Test("A check that changes nothing returns no actions", arguments: [
    makeCheck(),
    makeCheck(isScreenFilled: false),
])
func repeatsNothing(check: Check) {
    var (rules, _) = MouseRules.open(with: check, mode: .always)

    #expect(rules.handle(.checked(check), at: .now).isEmpty)
}

@Test("If macOS can't say which app is in front, the rules use the last one they knew", arguments: [
    (lastApp: "com.apple.systempreferences", mode: Mode.always, status: "On: paused while System Settings is in front"),
    (lastApp: "com.microsoft.rdc.macos", mode: .onlyWhileUsing, status: "On: keeping the menu bar hidden"),
])
func usesTheLastAppItKnew(lastApp: String, mode: Mode, status: String) {
    var (rules, _) = MouseRules.open(with: makeCheck(appInFront: lastApp), mode: mode)

    #expect(rules.handle(.checked(makeCheck(appInFront: nil)), at: .now).isEmpty)
    #expect(rules.status.rawValue == status)
}

@Test("The rules notice System Settings in front even during the wait after a permission change")
func noticesSystemSettingsDuringTheWait() {
    let start = SuspendingClock().now
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.permissionChanged, at: start)
    _ = rules.handle(.checked(makeCheck(appInFront: "com.apple.systempreferences")), at: start)

    #expect(rules.handle(.checked(makeCheck(appInFront: nil)), at: start.advanced(by: .seconds(1))).isEmpty)
    #expect(rules.status.rawValue == "On: paused while System Settings is in front")
}
