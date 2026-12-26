/// Something the Mac layer must do. The rules decide it, but never do it themselves.
public enum Action: Equatable, Sendable {
    case holdMouse
    case letGo
    /// Save that the app is on, and forget why it was off.
    case saveOn
    /// Save that the app is off, and why, so it's still off when it's opened again.
    case saveOff(OffReason)
    /// Close the app as a normal quit.
    case quit
    /// Remove the marker, so the app can start switched on next time.
    case removeMarker
}
