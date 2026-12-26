import Rules
import Testing

private let screen = Screen(
    frame: Frame(x: 0, y: 0, width: 2560, height: 1440),
    hasCameraNotch: false
)
private let fillingWindow = AppWindow(frame: screen.frame, owner: "com.microsoft.rdc.macos")

@Test("With permission but no filled screen, the app waits for Windows App without holding the mouse")
func opensWaitingForAFilledScreen() {
    let check = Check(hasPermission: true, screens: [screen], windows: [], appInFront: "com.apple.finder")

    let (rules, actions) = MouseRules.open(with: check, mode: .always)

    #expect(rules.status.rawValue == "On: waiting for Windows App to fill a screen")
    #expect(actions.isEmpty)
}

@Test("Without permission, the app shows the permission window and doesn't hold the mouse, even for a filled screen")
func opensNeedingPermission() {
    let check = Check(hasPermission: false, screens: [screen], windows: [fillingWindow], appInFront: "com.apple.finder")

    let (rules, actions) = MouseRules.open(with: check, mode: .always)

    #expect(rules.status.rawValue == "Needs permission in System Settings")
    #expect(actions == [.showPermissionWindow])
}

@Test("If the app opens switched off, it doesn't show the permission window", arguments: [
    (offReason: nil, lastRunEndedBadly: true),
    (offReason: OffReason.chosenByUser, lastRunEndedBadly: false),
])
func opensSwitchedOffWithoutAsking(offReason: OffReason?, lastRunEndedBadly: Bool) {
    let (_, actions) = MouseRules.open(
        with: makeCheck(hasPermission: false),
        mode: .always,
        offReason: offReason,
        lastRunEndedBadly: lastRunEndedBadly
    )

    #expect(!actions.contains(.showPermissionWindow))
}

@Test("With permission and a guarded screen, the app holds the mouse")
func opensHoldingTheMouse() {
    let check = Check(hasPermission: true, screens: [screen], windows: [fillingWindow], appInFront: "com.apple.finder")

    let (rules, actions) = MouseRules.open(with: check, mode: .always)

    #expect(rules.status.rawValue == "On: keeping the menu bar hidden")
    #expect(actions == [.holdMouse])
}

@Test("In the mode \"Only while I'm using it\", the app doesn't hold the mouse while another app is in front")
func opensWithoutHoldingWhileAnotherAppIsInFront() {
    let check = Check(hasPermission: true, screens: [screen], windows: [fillingWindow], appInFront: "com.apple.finder")

    let (rules, actions) = MouseRules.open(with: check, mode: .onlyWhileUsing)

    #expect(rules.status.rawValue == "On: waiting for you to use Windows App")
    #expect(actions.isEmpty)
}

@Test("While System Settings is in front, the app doesn't hold the mouse", arguments: [Mode.always, .onlyWhileUsing])
func opensPausedForSystemSettings(mode: Mode) {
    let check = Check(
        hasPermission: true,
        screens: [screen],
        windows: [fillingWindow],
        appInFront: "com.apple.systempreferences"
    )

    let (rules, actions) = MouseRules.open(with: check, mode: mode)

    #expect(rules.status.rawValue == "On: paused while System Settings is in front")
    #expect(actions.isEmpty)
}
