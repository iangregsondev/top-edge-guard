import Rules
import Testing

private let start = SuspendingClock().now
private let off = "Off: couldn't start. Choose Enabled to try again"

@Test("If macOS refuses and the permission is still there, the app switches off", arguments: [
    [], // It has never held the mouse.
    [Event.started, .checked(makeCheck(isScreenFilled: false)), .checked(makeCheck())], // It has, and is trying again.
])
func switchesOffWhenRefused(eventsBefore: [Event]) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    for event in eventsBefore {
        _ = rules.handle(event, at: start)
    }

    let actions = rules.handle(.refused(hasPermission: true), at: start)

    #expect(actions == [.letGo, .saveOff(.couldNotStart), .closePermissionWindow])
    #expect(rules.status.rawValue == off)
    #expect(rules.guardedScreens.isEmpty)
}

@Test("After a refusal, the app stays off and doesn't try again")
func staysOffAfterARefusal() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.refused(hasPermission: true), at: start)

    #expect(rules.handle(.checked(makeCheck()), at: start).isEmpty)
    #expect(rules.status.rawValue == off)
    #expect(rules.guardedScreens.isEmpty)

    #expect(rules.handle(.permissionChanged, at: start) == [.letGo])
    #expect(rules.status.rawValue == off)

    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: .seconds(1))).isEmpty)
    #expect(rules.status.rawValue == off)
}

@Test("If macOS refuses because the permission is gone, the app stays on and tries again once it's back")
func needsPermissionAfterARefusal() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)

    #expect(rules.handle(.refused(hasPermission: false), at: start).isEmpty)
    #expect(rules.status.rawValue == "Needs permission in System Settings")
    #expect(rules.guardedScreens.isEmpty)

    #expect(rules.handle(.checked(makeCheck()), at: start) == [.holdMouse])
}

@Test("If macOS refuses because the permission is gone, and the app has held the mouse, it quits")
func quitsAfterARefusalWithoutPermission() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.started, at: start)
    _ = rules.handle(.checked(makeCheck(isScreenFilled: false)), at: start)
    _ = rules.handle(.checked(makeCheck()), at: start)

    #expect(rules.handle(.refused(hasPermission: false), at: start) == [.letGo, .quit])
}

@Test("If the permission is gone and the app has held the mouse, it quits even when it's off")
func quitsWithoutPermissionEvenWhenOff() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.started, at: start)
    _ = rules.handle(.checked(makeCheck(isScreenFilled: false)), at: start)
    _ = rules.handle(.checked(makeCheck()), at: start)
    _ = rules.handle(.refused(hasPermission: true), at: start)

    #expect(rules.handle(.checked(makeCheck(hasPermission: false)), at: start) == [.letGo, .quit])
    #expect(rules.status.rawValue == off)
}

@Test("A refusal still counts during the wait after a permission change, and doesn't end the wait", arguments: [
    (hasPermission: true, actions: [Action.letGo, .saveOff(.couldNotStart), .closePermissionWindow], status: off, afterTheWait: []),
    (hasPermission: false, actions: [], status: "Needs permission in System Settings", afterTheWait: [Action.holdMouse]),
])
func countsARefusalDuringTheWait(hasPermission: Bool, actions: [Action], status: String, afterTheWait: [Action]) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.permissionChanged, at: start)

    #expect(rules.handle(.refused(hasPermission: hasPermission), at: start) == actions)
    #expect(rules.status.rawValue == status)

    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: .milliseconds(999))).isEmpty)
    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: .seconds(1))) == afterTheWait)
}
