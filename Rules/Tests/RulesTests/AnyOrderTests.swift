import Rules
import Testing

private let events: [(name: String, event: Event)] = [
    ("check: guarded", .checked(makeCheck())),
    ("check: not filled", .checked(makeCheck(isScreenFilled: false))),
    ("check: System Settings", .checked(makeCheck(appInFront: "com.apple.systempreferences"))),
    ("check: unknown app in front", .checked(makeCheck(appInFront: nil))),
    ("check: no permission", .checked(makeCheck(hasPermission: false))),
    ("permission changed", .permissionChanged),
    ("started", .started),
    ("refused", .refused(hasPermission: true)),
    ("refused: no permission", .refused(hasPermission: false)),
    ("stopped", .stopped(hasPermission: true)),
    ("stopped: no permission", .stopped(hasPermission: false)),
    ("enabled", .enabled(makeCheck())),
    ("enabled: no permission", .enabled(makeCheck(hasPermission: false))),
    ("switched off", .switchedOff),
    ("mode: only while using", .modeChanged(.onlyWhileUsing, makeCheck())),
    ("quitting", .quitting),
]

private extension Event {
    /// The check that comes with the event, if it has one.
    var check: Check? {
        switch self {
        case .checked(let check), .enabled(let check), .modeChanged(_, let check): check
        default: nil
        }
    }
}

/// Plays events, and works out for itself what the rules' actions mean, to check their promises.
private struct Story {
    var rules: MouseRules
    var names: [String] = []
    var mayBeHolding = false
    var hasHeld = false
    var isOff = false
    var hasProblem = false
    var hasQuit = false
    var isSystemSettingsInFront = false
    var lastPermissionChange: SuspendingClock.Instant?

    init(openedAt check: Check, offReason: OffReason?, lastRunEndedBadly: Bool) {
        let (rules, actions) = MouseRules.open(
            with: check, mode: .always, offReason: offReason, lastRunEndedBadly: lastRunEndedBadly
        )
        self.rules = rules
        hasProblem = lastRunEndedBadly || (offReason != nil && offReason != .chosenByUser)
        isOff = hasProblem || offReason == .chosenByUser
        mayBeHolding = actions.contains(.holdMouse)
    }

    /// Plays one event, and returns the first promise it breaks.
    mutating func play(_ next: (name: String, event: Event), at time: SuspendingClock.Instant) -> String? {
        names.append(next.name)
        let hadQuit = hasQuit
        var userChoseEnabled = false
        var isPermissionGone = false
        var hasRemovedMarker = false
        switch next.event {
        case .permissionChanged: lastPermissionChange = time
        case .started: (mayBeHolding, hasHeld) = (true, true)
        case .refused(let hasPermission):
            mayBeHolding = false
            isPermissionGone = !hasPermission
        case .stopped(let hasPermission):
            (mayBeHolding, hasHeld) = (false, true)
            isPermissionGone = !hasPermission
        case .enabled: userChoseEnabled = true
        case .quitting: hasQuit = true
        default: break
        }

        // Once the app is quitting, the rules ignore these.
        if !hadQuit {
            switch next.event {
            case .refused(hasPermission: true), .stopped(hasPermission: true): hasProblem = true
            case .enabled: hasProblem = false
            default: break
            }
        }

        let isWaiting = lastPermissionChange.map { $0.duration(to: time) < .seconds(1) } ?? false
        if let check = next.event.check {
            if let app = check.appInFront { isSystemSettingsInFront = app == "com.apple.systempreferences" }
            if !check.hasPermission && !isWaiting { isPermissionGone = true }
        }

        let actions = rules.handle(next.event, at: time)
        for action in actions {
            switch action {
            case .holdMouse:
                if mayBeHolding { return "asked to hold the mouse twice" }
                mayBeHolding = true
            case .letGo: mayBeHolding = false
            case .showPermissionWindow:
                if !userChoseEnabled { return "showed the permission window without the user choosing Enabled" }
            case .closePermissionWindow: break
            case .saveOn:
                if !userChoseEnabled { return "switched on without the user choosing Enabled" }
                isOff = false
            case .saveOff: isOff = true
            case .quit: hasQuit = true
            case .removeMarker: hasRemovedMarker = true
            }
        }

        if case .quitting = next.event {
            if mayBeHolding { return "quit without letting go" }
            if hasProblem && hasRemovedMarker { return "removed the marker after a problem" }
            if !hasProblem && !hasRemovedMarker { return "kept the marker without a problem" }
        } else if hasRemovedMarker {
            return "removed the marker while still open"
        }

        if hadQuit {
            if mayBeHolding { return "held the mouse after quitting" }
            return actions.allSatisfy { $0 == .letGo || $0 == .removeMarker } ? nil : "did something after quitting"
        }
        if let index = actions.firstIndex(of: .letGo), index != 0 { return "did something before letting go" }
        if actions.contains(.quit) && !hasHeld { return "quit without having held the mouse" }
        if isPermissionGone && hasHeld && !hasQuit { return "didn't quit without permission" }
        if mayBeHolding && isSystemSettingsInFront { return "held the mouse while System Settings was in front" }
        if mayBeHolding && isOff { return "held the mouse while off" }
        if mayBeHolding && isWaiting { return "held the mouse during the wait" }
        if mayBeHolding != (rules.status == .keepingMenuBarHidden) && !hasQuit { return "showed the wrong status" }
        if rules.isEnabled == isOff { return "was wrong about being enabled" }
        if mayBeHolding == rules.guardedScreens.isEmpty && !hasQuit { return "listed the wrong guarded screens" }
        return nil
    }
}

@Test("In any order of events, the app keeps its promises", arguments: [
    (offReason: nil, lastRunEndedBadly: false),
    (offReason: OffReason.stoppedByMacOS, lastRunEndedBadly: false),
    (offReason: .chosenByUser, lastRunEndedBadly: false),
    (offReason: nil, lastRunEndedBadly: true),
])
func keepsItsPromisesInAnyOrder(offReason: OffReason?, lastRunEndedBadly: Bool) {
    let start = SuspendingClock().now
    var stories = [Story(openedAt: makeCheck(), offReason: offReason, lastRunEndedBadly: lastRunEndedBadly)]

    // Every possible story of 4 events, 0.4 seconds apart, so the wait covers a few of them.
    for step in 1...4 {
        let time = start.advanced(by: .milliseconds(400 * step))
        var longerStories: [Story] = []
        for story in stories {
            for event in events {
                var longer = story
                if let brokenPromise = longer.play(event, at: time) {
                    Issue.record("The app \(brokenPromise): \(longer.names.joined(separator: " → "))")
                    return
                }
                longerStories.append(longer)
            }
        }
        stories = longerStories
    }
}
