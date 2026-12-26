import Rules
import Testing

private let start = SuspendingClock().now
private let endedBadly = "Off: didn't close properly last time. Choose Enabled to restart"

@Test("After a bad ending, the app starts switched off and saves why", arguments: [
    nil,
    OffReason.chosenByUser,
    .endedBadly, // The run before that ended badly too.
])
func startsOffAfterABadEnding(savedReason: OffReason?) {
    var (rules, actions) = MouseRules.open(
        with: makeCheck(), mode: .always, offReason: savedReason, lastRunEndedBadly: true
    )

    #expect(actions == [.letGo, .saveOff(.endedBadly), .closePermissionWindow])
    #expect(rules.status.rawValue == endedBadly)
    #expect(rules.guardedScreens.isEmpty)

    #expect(rules.handle(.checked(makeCheck()), at: start).isEmpty)
    #expect(rules.status.rawValue == endedBadly)
}

@Test("If the app was off when it closed, it's still off for the same reason when it's opened again", arguments: [
    (reason: OffReason.stoppedByMacOS, status: "Off: macOS stopped it. Choose Enabled to restart"),
    (reason: .couldNotStart, status: "Off: couldn't start. Choose Enabled to try again"),
    (reason: .endedBadly, status: endedBadly),
    (reason: .chosenByUser, status: "Off"),
])
func staysOffAfterReopening(reason: OffReason, status: String) {
    var (rules, actions) = MouseRules.open(
        with: makeCheck(), mode: .always, offReason: reason, lastRunEndedBadly: false
    )

    #expect(actions.isEmpty)
    #expect(rules.status.rawValue == status)
    #expect(rules.guardedScreens.isEmpty)

    #expect(rules.handle(.checked(makeCheck(hasPermission: false)), at: start).isEmpty)
    #expect(rules.status.rawValue == status)
}

@Test("A bad ending doesn't replace a more important reason", arguments: [OffReason.stoppedByMacOS, .couldNotStart])
func keepsAMoreImportantReasonAfterABadEnding(reason: OffReason) {
    let (rules, actions) = MouseRules.open(
        with: makeCheck(), mode: .always, offReason: reason, lastRunEndedBadly: true
    )

    #expect(actions == [.letGo, .saveOff(reason), .closePermissionWindow])
    #expect(rules.status.rawValue != endedBadly)
}
