/// Decides when to hold the mouse, let go, switch off or quit.
///
/// It remembers what has happened since the app opened, so the order of events matters.
public struct MouseRules: Sendable {
    public private(set) var status: Status
    /// Whether the user wants the app to work. It may still need permission, or be paused.
    public var isEnabled: Bool { offReason == nil }
    /// The screens to stop the cursor on. Empty unless the app should hold the mouse.
    public private(set) var guardedScreens: [Screen]
    /// Every screen, from the same check as `guardedScreens`.
    public private(set) var allScreens: [Screen]

    private var mode: Mode
    /// The last app that macOS said was in front. It can't always say.
    private var appInFront: String?
    /// Why the app is off, or `nil` while it's on.
    private var offReason: OffReason?
    /// Whether the last action about the mouse was to hold it, not to let go.
    private var hasAskedToHold = false
    /// Whether macOS has let the app hold the mouse at any time since it opened.
    private var hasHeldMouse = false
    private var hasQuit = false
    /// When a permission last changed, until the wait after it is over.
    private var lastPermissionChange: SuspendingClock.Instant?

    private init(check: Check, mode: Mode, offReason: OffReason?) {
        self.mode = mode
        self.offReason = offReason
        appInFront = check.appInFront
        allScreens = check.screens
        (status, guardedScreens) = Self.decide(from: check, appInFront: appInFront, mode: mode, offReason: offReason)
    }

    /// Starts the rules when the app opens. The first check comes with it, so they never
    /// have to deal with "unknown".
    ///
    /// `offReason` is the one that was saved, or `nil` if the app was on.
    /// `lastRunEndedBadly` is whether the marker was still there. After a problem, a normal
    /// quit keeps it too, in case `offReason` was lost.
    public static func open(
        with check: Check,
        mode: Mode,
        offReason: OffReason?,
        lastRunEndedBadly: Bool
    ) -> (rules: MouseRules, actions: [Action]) {
        var rules = MouseRules(check: check, mode: mode, offReason: offReason)
        let actions: [Action] = if lastRunEndedBadly {
            rules.switchOff(because: .endedBadly)
        } else if rules.status == .needsPermission {
            [.showPermissionWindow]
        } else {
            rules.holdOrLetGo()
        }
        return (rules, actions)
    }

    /// Takes everything that happens after opening, and returns what the Mac layer must do.
    ///
    /// `time` is when it happened. `SuspendingClock` pauses while the Mac is asleep.
    public mutating func handle(_ event: Event, at time: SuspendingClock.Instant) -> [Action] {
        if hasQuit {
            switch event {
            // If macOS lets the app hold the mouse after all, it must still let go.
            case .started: return [.letGo]
            case .quitting: break // Decided below, like any other normal quit.
            default: return []
            }
        }

        switch event {
        case .checked(let check):
            return use(check, at: time)

        case .permissionChanged:
            lastPermissionChange = time
            if offReason == nil && status != .needsPermission { status = .pausedForPermissionChange }
            guardedScreens = []
            // Always let go: doing it twice is harmless, but missing it once isn't.
            hasAskedToHold = false
            return [.letGo]

        case .started:
            hasHeldMouse = true
            // If the app has let go in the meantime, macOS must hear it again.
            return hasAskedToHold ? [] : [.letGo]

        case .refused(let hasPermission):
            return hasPermission ? switchOff(because: .couldNotStart) : stopWithoutPermission()

        case .stopped(let hasPermission):
            // macOS can only stop the app if it had let it start.
            hasHeldMouse = true
            return hasPermission ? switchOff(because: .stoppedByMacOS) : stopWithoutPermission()

        case .enabled(let check):
            offReason = nil
            // This only shows if the wait isn't over, because the check isn't used then.
            status = check.hasPermission ? .pausedForPermissionChange : .needsPermission

            var actions = use(check, at: time)
            actions.insert(.saveOn, at: actions.first == .letGo ? 1 : 0)
            if status == .needsPermission && !hasQuit { actions.append(.showPermissionWindow) }
            return actions

        case .switchedOff:
            return switchOff(because: .chosenByUser)

        case .modeChanged(let newMode, let check):
            mode = newMode
            return use(check, at: time)

        case .quitting:
            hasQuit = true
            // The reason may not have been saved, so the marker makes sure the app starts off.
            let isOffAfterProblem = offReason?.isProblem == true
            return isOffAfterProblem ? [.letGo] : [.letGo, .removeMarker]
        }
    }

    /// Decides what to do from a check, unless the wait after a permission change isn't over.
    private mutating func use(_ check: Check, at time: SuspendingClock.Instant) -> [Action] {
        // Remember this even during the wait, so System Settings is never missed.
        appInFront = check.appInFront ?? appInFront

        if let lastPermissionChange, lastPermissionChange.duration(to: time) < .seconds(1) { return [] }
        lastPermissionChange = nil

        allScreens = check.screens
        (status, guardedScreens) = Self.decide(from: check, appInFront: appInFront, mode: mode, offReason: offReason)
        if !check.hasPermission && hasHeldMouse { return quit() }
        return holdOrLetGo()
    }

    /// The missing permission is why macOS refused or stopped the app, so that isn't a reason to switch off.
    private mutating func stopWithoutPermission() -> [Action] {
        hasAskedToHold = false
        (status, guardedScreens) = (offReason?.status ?? .needsPermission, [])
        return hasHeldMouse ? quit() : []
    }

    private mutating func switchOff(because newReason: OffReason) -> [Action] {
        let reason = min(offReason ?? newReason, newReason)
        offReason = reason
        hasAskedToHold = false
        (status, guardedScreens) = (reason.status, [])
        // The rules don't know whether the user has closed the window, so always ask.
        return [.letGo, .saveOff(reason), .closePermissionWindow]
    }

    private mutating func quit() -> [Action] {
        hasQuit = true
        return [.letGo, .quit]
    }

    /// Asks to hold the mouse or let go, but only when that's a change.
    private mutating func holdOrLetGo() -> [Action] {
        let shouldHold = status == .keepingMenuBarHidden
        if shouldHold == hasAskedToHold { return [] }

        hasAskedToHold = shouldHold
        return [shouldHold ? .holdMouse : .letGo]
    }

    private static func decide(
        from check: Check,
        appInFront: String?,
        mode: Mode,
        offReason: OffReason?
    ) -> (status: Status, guardedScreens: [Screen]) {
        if let offReason { return (offReason.status, []) }
        guard check.hasPermission else { return (.needsPermission, []) }

        let filled = filledScreens(in: check.screens, by: check.windows)
        if filled.isEmpty { return (.waitingForFilledScreen, []) }
        if appInFront == systemSettingsIdentifier { return (.pausedForSystemSettings, []) }

        // "Rules." means the function, not the property with the same name.
        let guarded = Rules.guardedScreens(from: filled, mode: mode, appInFront: appInFront)
        return guarded.isEmpty ? (.waitingForUse, []) : (.keepingMenuBarHidden, guarded)
    }
}
