import Rules
import Testing

private let start = SuspendingClock().now

@Test("Changing the mode works straight away, and lasts", arguments: [
    (from: Mode.always, to: Mode.onlyWhileUsing, action: Action.letGo, status: "On: waiting for you to use Windows App"),
    (from: .onlyWhileUsing, to: .always, action: .holdMouse, status: "On: keeping the menu bar hidden"),
])
func changesTheMode(from: Mode, to: Mode, action: Action, status: String) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: from)

    #expect(rules.handle(.modeChanged(to, makeCheck()), at: start) == [action])
    #expect(rules.status.rawValue == status)

    #expect(rules.handle(.checked(makeCheck()), at: start).isEmpty)
    #expect(rules.status.rawValue == status)
}

@Test("While the app is off or waiting, it remembers a new mode without holding the mouse", arguments: [
    Event.switchedOff,
    .permissionChanged,
])
func remembersTheModeForLater(eventBefore: Event) {
    var (rules, _) = MouseRules.open(with: makeCheck(), mode: .onlyWhileUsing)
    _ = rules.handle(eventBefore, at: start)

    #expect(rules.handle(.modeChanged(.always, makeCheck()), at: start).isEmpty)

    #expect(rules.handle(.enabled(makeCheck()), at: start.advanced(by: .seconds(1))) == [.saveOn, .holdMouse])
}
