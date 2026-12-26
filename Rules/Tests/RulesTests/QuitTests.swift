import Rules
import Testing

private let start = SuspendingClock().now

@Test("If the permission is gone and the app has held the mouse, it lets go and quits", arguments: [
    [], // Still holding the mouse.
    [Event.checked(makeCheck(isScreenFilled: false))], // It has let go since.
    [.permissionChanged], // It let go because of the change, then waited.
])
func quitsWithoutPermission(eventsBefore: [Event]) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.started, at: start)
    for event in eventsBefore {
        _ = rules.handle(event, at: start)
    }

    let actions = rules.handle(.checked(makeCheck(hasPermission: false)), at: start.advanced(by: .seconds(1)))

    #expect(actions == [.letGo, .quit])
}

@Test("If the permission is gone but the app never held the mouse, it stays open")
func staysOpenIfItNeverHeldTheMouse() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)

    let actions = rules.handle(.checked(makeCheck(hasPermission: false)), at: start)

    #expect(actions == [.letGo])
    #expect(rules.status.rawValue == "Needs permission in System Settings")
}

@Test("If macOS starts the app after it let go, it lets go again, and that counts as having held the mouse")
func letsGoAgainAfterALateStart() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.checked(makeCheck(isScreenFilled: false)), at: start)

    #expect(rules.handle(.started, at: start) == [.letGo])
    #expect(rules.handle(.checked(makeCheck(hasPermission: false)), at: start) == [.letGo, .quit])
}

@Test("After quitting, the app only lets go, and only if macOS starts it late", arguments: [
    (event: Event.checked(makeCheck()), actions: []),
    (event: .checked(makeCheck(hasPermission: false)), actions: []),
    (event: .permissionChanged, actions: []),
    (event: .started, actions: [Action.letGo]),
])
func onlyLetsGoAfterQuitting(event: Event, actions: [Action]) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.started, at: start)
    _ = rules.handle(.checked(makeCheck(isScreenFilled: false)), at: start)
    _ = rules.handle(.checked(makeCheck(hasPermission: false)), at: start)

    #expect(rules.handle(event, at: start) == actions)
}
