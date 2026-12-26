/// Something that happened on the Mac or that the user chose. The Mac layer and the
/// interface report it, and the rules decide what it means.
public enum Event: Sendable {
    /// The app checked the Mac, either regularly or because a different app came to the front.
    case checked(Check)
    /// The permission of any app changed, not only this one. macOS doesn't say which.
    case permissionChanged
    /// macOS let the app hold the mouse, in answer to `Action.holdMouse`.
    case started
    /// macOS refused, in answer to `Action.holdMouse`. The permission was checked again straight away.
    case refused(hasPermission: Bool)
    /// macOS stopped the app holding the mouse. The permission was checked again straight away.
    ///
    /// Never report the app's own letting go as this.
    case stopped(hasPermission: Bool)
    /// The user chose Enabled. The app checked the Mac again straight away.
    case enabled(Check)
    /// The user switched the app off.
    case switchedOff
    /// The user changed the mode. The app checked the Mac again straight away.
    case modeChanged(Mode, Check)
    /// A normal quit is happening, and nothing can stop it now.
    case quitting
}
