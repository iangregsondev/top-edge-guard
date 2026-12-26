import Rules
import Testing

private let start = SuspendingClock().now
private let off = "Off: macOS stopped it. Choose Enabled to restart"

/// What can happen before the message arrives. It counts even if the app has already let go.
private let eventsBeforeStopping: [[Event]] = [
    [], // Still holding the mouse.
    [.checked(makeCheck(isScreenFilled: false))], // It has let go.
    [.permissionChanged], // It has let go, and is waiting.
]

@Test("If macOS stops the app and the permission is still there, it switches off and stays off", arguments: eventsBeforeStopping)
func switchesOffWhenStopped(eventsBefore: [Event]) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    for event in [.started] + eventsBefore {
        _ = rules.handle(event, at: start)
    }

    let actions = rules.handle(.stopped(hasPermission: true), at: start)

    #expect(actions == [.letGo, .saveOff(.stoppedByMacOS), .closePermissionWindow])
    #expect(rules.status.rawValue == off)
    #expect(rules.guardedScreens.isEmpty)

    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: .seconds(1))).isEmpty)
    #expect(rules.status.rawValue == off)
}

@Test("If macOS stops the app because the permission is gone, it quits without switching off", arguments: eventsBeforeStopping)
func quitsWhenStoppedWithoutPermission(eventsBefore: [Event]) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    for event in [.started] + eventsBefore {
        _ = rules.handle(event, at: start)
    }

    let actions = rules.handle(.stopped(hasPermission: false), at: start)

    #expect(actions == [.letGo, .quit])
    #expect(rules.status.rawValue == "Needs permission in System Settings")
    #expect(rules.guardedScreens.isEmpty)
}

@Test("If macOS both refuses and stops the app, \"macOS stopped it\" is kept, whichever came first", arguments: [
    [Event.refused(hasPermission: true), .stopped(hasPermission: true)],
    [.stopped(hasPermission: true), .refused(hasPermission: true)],
])
func keepsTheMostImportantReason(events: [Event]) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(events[0], at: start)

    #expect(rules.handle(events[1], at: start) == [.letGo, .saveOff(.stoppedByMacOS), .closePermissionWindow])
    #expect(rules.status.rawValue == off)
}

@Test("If the app is already off when macOS stops it without permission, it quits and keeps its reason")
func keepsItsReasonWhenStoppedWithoutPermission() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.refused(hasPermission: true), at: start)

    #expect(rules.handle(.stopped(hasPermission: false), at: start) == [.letGo, .quit])
    #expect(rules.status.rawValue == "Off: couldn't start. Choose Enabled to try again")
}
