import AppKit
import Rules

/// Looks at the Mac for the rules. It finds out where windows are, never what's in them.
enum MacCheck {
    static func run() -> Check {
        Check(
            hasPermission: AXIsProcessTrusted(),
            screens: screens(),
            windows: windows(),
            appInFront: NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        )
    }

    private static func screens() -> [Screen] {
        NSScreen.screens.compactMap { screen in
            // `NSScreen` measures from the bottom-left, but the rules need the top-left.
            guard let id = screen.cgDirectDisplayID else { return nil }
            return Screen(frame: Frame(CGDisplayBounds(id)), hasCameraNotch: screen.safeAreaInsets.top > 0)
        }
    }

    private static func windows() -> [AppWindow] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[CFString: Any]] ?? []

        return list.compactMap { window in
            guard let bounds = window[kCGWindowBounds] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: bounds),
                  let processID = window[kCGWindowOwnerPID] as? pid_t
            else { return nil }

            let owner = NSRunningApplication(processIdentifier: processID)?.bundleIdentifier
            return AppWindow(frame: Frame(rect), owner: owner)
        }
    }
}

extension Frame {
    fileprivate init(_ rect: CGRect) {
        self.init(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height)
    }
}
