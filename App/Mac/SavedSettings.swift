import Foundation
import Rules

/// What the app remembers after it closes. macOS keeps separate settings for each copy.
///
/// The rules decide what the saved text means.
enum SavedSettings {
    private static let modeKey = "mode"
    private static let offReasonKey = "offReason"

    static var mode: Mode {
        get { Mode(saved: UserDefaults.standard.string(forKey: modeKey)) }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: modeKey) }
    }

    /// Why the app is off, or `nil` if it's on.
    static var offReason: OffReason? {
        get {
            // If the saved value isn't text, `string(forKey:)` would say there's nothing
            // there, and the app would start switched on.
            let saved = UserDefaults.standard.object(forKey: offReasonKey)
            return OffReason(saved: saved.map { "\($0)" })
        }
        set { UserDefaults.standard.set(newValue?.savedText, forKey: offReasonKey) }
    }
}
