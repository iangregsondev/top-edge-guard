/// The one line that tells the user whether they're protected, and why not if they aren't.
///
/// When more than one fits, the first one here is shown.
public enum Status: String, CaseIterable, Sendable {
    case stoppedByMacOS = "Off: macOS stopped it. Choose Enabled to restart"
    case couldNotStart = "Off: couldn't start. Choose Enabled to try again"
    case endedBadly = "Off: didn't close properly last time. Choose Enabled to restart"
    case off = "Off"
    case needsPermission = "Needs permission in System Settings"
    case pausedForPermissionChange = "On: paused for a moment after a permission change"
    case keepingMenuBarHidden = "On: keeping the menu bar hidden"
    case waitingForFilledScreen = "On: waiting for Windows App to fill a screen"
    case pausedForSystemSettings = "On: paused while System Settings is in front"
    case waitingForUse = "On: waiting for you to use Windows App"
}
