import Rules
import Testing

private let start = SuspendingClock().now

@Test("When the user switches the app off, it lets go and stays off")
func switchesOffWhenAsked() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)

    #expect(rules.handle(.switchedOff, at: start) == [.letGo, .saveOff(.chosenByUser), .closePermissionWindow])
    #expect(rules.status.rawValue == "Off")
    #expect(rules.guardedScreens.isEmpty)

    #expect(rules.handle(.checked(makeCheck()), at: start).isEmpty)
    #expect(rules.status.rawValue == "Off")
}

@Test("Switching the app off doesn't hide a problem that already switched it off")
func switchingOffKeepsAProblem() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.refused(hasPermission: true), at: start)

    #expect(rules.handle(.switchedOff, at: start) == [.letGo, .saveOff(.couldNotStart), .closePermissionWindow])
    #expect(rules.status.rawValue == "Off: couldn't start. Choose Enabled to try again")
}

@Test("Choosing Enabled switches the app on, whatever switched it off", arguments: [
    OffReason.stoppedByMacOS, .couldNotStart, .endedBadly, .chosenByUser,
])
func switchesOnWhenAsked(reason: OffReason) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always, offReason: reason, lastRunEndedBadly: false)

    #expect(rules.handle(.enabled(makeCheck()), at: start) == [.saveOn, .holdMouse])
    #expect(rules.status.rawValue == "On: keeping the menu bar hidden")
}

@Test("Choosing Enabled uses the check that comes with it", arguments: [
    (check: makeCheck(hasPermission: false),
     actions: [Action.saveOn, .showPermissionWindow], status: "Needs permission in System Settings"),
    (check: makeCheck(isScreenFilled: false),
     actions: [.saveOn], status: "On: waiting for Windows App to fill a screen"),
])
func usesTheCheckThatComesWithEnabled(check: Check, actions: [Action], status: String) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always, offReason: .chosenByUser, lastRunEndedBadly: false)

    #expect(rules.handle(.enabled(check), at: start) == actions)
    #expect(rules.status.rawValue == status)
}

@Test("Each time the user chooses Enabled, the app tries once")
func triesOnceEachTime() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always, offReason: .couldNotStart, lastRunEndedBadly: false)

    for _ in 1...2 {
        #expect(rules.handle(.enabled(makeCheck()), at: start) == [.saveOn, .holdMouse])
        #expect(rules.handle(.refused(hasPermission: true), at: start) == [.letGo, .saveOff(.couldNotStart), .closePermissionWindow])
        #expect(rules.handle(.checked(makeCheck()), at: start).isEmpty)
    }
}

@Test("Choosing Enabled doesn't skip the wait after a permission change", arguments: [
    (hasPermission: true, actions: [Action.saveOn], status: "On: paused for a moment after a permission change"),
    (hasPermission: false, actions: [.saveOn, .showPermissionWindow], status: "Needs permission in System Settings"),
])
func enablingDoesNotSkipTheWait(hasPermission: Bool, actions: [Action], status: String) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always, offReason: .chosenByUser, lastRunEndedBadly: false)
    _ = rules.handle(.permissionChanged, at: start)

    let early = Event.enabled(makeCheck(hasPermission: hasPermission))
    #expect(rules.handle(early, at: start.advanced(by: .milliseconds(500))) == actions)
    #expect(rules.status.rawValue == status)

    #expect(rules.handle(.checked(makeCheck()), at: start.advanced(by: .seconds(1))) == [.holdMouse])
}

@Test("If the permission is gone and the app has held the mouse, choosing Enabled makes it quit, switched on")
func enablingWithoutPermissionQuits() {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .always)
    _ = rules.handle(.started, at: start)
    _ = rules.handle(.switchedOff, at: start)

    #expect(rules.handle(.enabled(makeCheck(hasPermission: false)), at: start) == [.letGo, .saveOn, .quit])
}

@Test("The app is enabled until it's switched off, even if it needs permission", arguments: [true, false])
func knowsWhetherItIsEnabled(hasPermission: Bool) {
    let check = makeCheck(hasPermission: hasPermission)
    var (rules, _) = MouseRules.open(with: check, mode: .always)
    #expect(rules.isEnabled)

    _ = rules.handle(.switchedOff, at: start)
    #expect(!rules.isEnabled)

    _ = rules.handle(.enabled(check), at: start)
    #expect(rules.isEnabled)
}
