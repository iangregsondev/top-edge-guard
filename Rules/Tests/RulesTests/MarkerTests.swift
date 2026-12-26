import Rules
import Testing

private let start = SuspendingClock().now

@Test("A normal quit while the app is on removes the marker", arguments: [
    makeCheck(), // Asking to hold the mouse.
    makeCheck(hasPermission: false), // On, but it needs permission.
])
func removesTheMarkerWhileOn(check: Check) {
    var (rules, _) = MouseRules.open(with: check, mode: .always)

    #expect(rules.handle(.quitting, at: start) == [.letGo, .removeMarker])
}

@Test("A normal quit while the app is off because of a problem keeps the marker", arguments: [
    (lastRunEndedBadly: true, events: []),
    (lastRunEndedBadly: false, events: [Event.stopped(hasPermission: true)]),
    (lastRunEndedBadly: false, events: [.refused(hasPermission: true)]),
])
func keepsTheMarkerAfterAProblem(lastRunEndedBadly: Bool, events: [Event]) {
    var (rules, _) = MouseRules.open(
        with: makeCheck(), mode: .always, offReason: nil, lastRunEndedBadly: lastRunEndedBadly
    )
    for event in events {
        _ = rules.handle(event, at: start)
    }

    #expect(rules.handle(.quitting, at: start) == [.letGo])
}

@Test("A normal quit after the user switched the app off, with no problem before that, removes the marker")
func removesTheMarkerAfterTheUserSwitchedItOff() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.switchedOff, at: start)

    #expect(rules.handle(.quitting, at: start) == [.letGo, .removeMarker])
}

@Test("Quitting because the permission is gone is a normal quit, so it removes the marker")
func removesTheMarkerWhenQuittingWithoutPermission() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.started, at: start)
    _ = rules.handle(.checked(makeCheck(hasPermission: false)), at: start)

    #expect(rules.handle(.quitting, at: start) == [.letGo, .removeMarker])
}
