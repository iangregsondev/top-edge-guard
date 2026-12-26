import Rules
import Testing

private let start = SuspendingClock().now
private let paused = "On: paused for a moment after a permission change"

@Test("When any permission changes, the app lets go, even if it wasn't holding the mouse", arguments: [
    makeCheck(),
    makeCheck(isScreenFilled: false),
])
func letsGoWhenAnyPermissionChanges(check: Check) {
    var (rules, _) = MouseRules.open(with: check, mode: .always)

    let actions = rules.handle(.permissionChanged, at: start)

    #expect(actions == [.letGo])
    #expect(rules.status.rawValue == paused)
    #expect(rules.guardedScreens.isEmpty)
}

@Test("After a permission change, checks are ignored until 1 second has passed", arguments: [
    (wait: Duration.zero, actions: [], status: paused),
    (wait: .milliseconds(999), actions: [], status: paused),
    (wait: .seconds(1), actions: [Action.holdMouse], status: "On: keeping the menu bar hidden"),
])
func waitsAfterAPermissionChange(wait: Duration, actions: [Action], status: String) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.permissionChanged, at: start)

    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: wait)) == actions)
    #expect(rules.status.rawValue == status)
}

@Test("Another permission change starts the wait again")
func waitsAgainAfterAnotherChange() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.permissionChanged, at: start)
    _ = rules.handle(.permissionChanged, at: start.advanced(by: .milliseconds(600)))

    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: .milliseconds(1_400))).isEmpty)
    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: .milliseconds(1_900))) == [.holdMouse])
}

@Test("If the last check found no permission, the status still says so during the wait")
func stillNeedsPermissionDuringTheWait() {
    var (rules, _) = MouseRules.open(with: makeCheck(hasPermission: false), mode: .always)

    _ = rules.handle(.permissionChanged, at: start)

    #expect(rules.status.rawValue == "Needs permission in System Settings")
}
