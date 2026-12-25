/// Where the cursor is, in points, measured like a `Frame`.
public struct Position: Equatable, Sendable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// How close to the top of a guarded screen the cursor may get, in points.
///
/// 4 points was tried and still let the menu bar drop down.
public enum Distance: Double, Sendable {
    case eight = 8
    case twelve = 12
    case sixteen = 16
}

/// Where the cursor may go when a mouse movement would put it at `position`.
///
/// `previous` is where the cursor really was before the movement, so it's always on a screen.
///
/// `guardedScreens` and `allScreens` must come from the same check. If a screen moved
/// in between, it wouldn't be found in both, and the cursor wouldn't be stopped there.
public func cursorPosition(
    for position: Position,
    from previous: Position,
    guardedScreens: [Screen],
    allScreens: [Screen],
    distance: Distance,
    isCmdHeld: Bool
) -> Position {
    if isCmdHeld { return position }

    // Past the edge of every screen, the cursor stays on the screen it came from.
    let currentScreen = allScreens.first { $0.frame.contains(position) }
        ?? allScreens.first { $0.frame.contains(previous) }
    guard let screen = currentScreen, guardedScreens.contains(screen) else { return position }

    let x = screen.frame.nearestX(to: position.x)
    let isBelowAnotherScreen = allScreens.contains { other in
        abs(other.frame.bottom - screen.frame.y) < 1 && other.frame.spans(x: x)
    }
    if isBelowAnotherScreen { return position }

    let highest = screen.frame.y + distance.rawValue
    return Position(x: position.x, y: max(position.y, highest))
}
