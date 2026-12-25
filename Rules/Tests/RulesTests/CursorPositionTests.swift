import Rules
import Testing

private let screen = Screen(frame: Frame(x: 2560, y: 604, width: 1728, height: 1117), hasCameraNotch: true)
private let leftScreen = Screen(frame: Frame(x: 0, y: 0, width: 2560, height: 1440), hasCameraNotch: false)
private let upperScreen = Screen(frame: Frame(x: 2560, y: -836, width: 2560, height: 1440), hasCameraNotch: false)

private func cursor(
    for position: Position,
    from previous: Position = Position(x: 3000, y: 1000),
    guarded: [Screen] = [screen],
    all: [Screen] = [leftScreen, screen],
    distance: Distance = .eight,
    isCmdHeld: Bool = false
) -> Position {
    cursorPosition(
        for: position,
        from: previous,
        guardedScreens: guarded,
        allScreens: all,
        distance: distance,
        isCmdHeld: isCmdHeld
    )
}

@Test("The cursor stops at the chosen distance from the top", arguments: [
    (Distance.eight, 612.0),
    (Distance.twelve, 616.0),
    (Distance.sixteen, 620.0),
])
func cursorStopsAtDistance(distance: Distance, stoppedY: Double) {
    let stopped = cursor(for: Position(x: 3000, y: 604), distance: distance)

    #expect(stopped == Position(x: 3000, y: stoppedY))
}

@Test("The cursor can slide sideways along the top edge", arguments: [2560.0, 3000.5, 4287.0])
func cursorSlidesSideways(x: Double) {
    let stopped = cursor(for: Position(x: x, y: 607))

    #expect(stopped == Position(x: x, y: 612))
}

@Test("The cursor is left alone below the top edge", arguments: [612.0, 612.5, 1720.0])
func cursorIsLeftAloneBelowTopEdge(y: Double) {
    let position = Position(x: 3000, y: y)

    #expect(cursor(for: position) == position)
}

@Test("The cursor is left alone on a screen that isn't guarded", arguments: [
    Position(x: 1000, y: 0), // at the top of the screen on the left
    Position(x: 2559.5, y: 604), // just left of the guarded screen
    Position(x: 4288, y: 604), // just right of the guarded screen
])
func cursorIsLeftAloneOnUnguardedScreen(position: Position) {
    let rightScreen = Screen(frame: Frame(x: 4288, y: 0, width: 2560, height: 1440), hasCameraNotch: false)

    #expect(cursor(for: position, all: [leftScreen, screen, rightScreen]) == position)
}

@Test("Each guarded screen stops the cursor at its own top", arguments: [
    (Position(x: 1000, y: 0), Position(x: 1000, y: 8)),
    (Position(x: 3000, y: 604), Position(x: 3000, y: 612)),
])
func eachGuardedScreenStopsCursorAtItsOwnTop(position: Position, stopped: Position) {
    #expect(cursor(for: position, guarded: [leftScreen, screen]) == stopped)
}

@Test("The cursor is stopped however far past the top it would go", arguments: [
    Position(x: 2560, y: 603.5),
    Position(x: 3000, y: 500),
    Position(x: 4287.5, y: -2000),
])
func cursorIsStoppedPastTheTop(position: Position) {
    #expect(cursor(for: position) == Position(x: position.x, y: 612))
}

@Test("The cursor is stopped in the top corners, even if it would go past the side", arguments: [
    Position(x: 2559.5, y: 606),
    Position(x: 4288, y: 606),
    Position(x: 4290, y: 600),
])
func cursorIsStoppedInTopCorners(position: Position) {
    #expect(cursor(for: position, all: [screen]) == Position(x: position.x, y: 612))
}

@Test("The cursor is left alone when it's pushed past the side of an unguarded screen")
func cursorIsLeftAlonePastSideOfUnguardedScreen() {
    let position = Position(x: 2565, y: 100)

    #expect(cursor(for: position, from: Position(x: 2559, y: 100)) == position)
}

@Test("The cursor is left alone on or past an unguarded screen above a guarded one", arguments: [500.0, -900.0])
func cursorIsLeftAloneOnUnguardedScreenAbove(y: Double) {
    let position = Position(x: 3000, y: y)

    #expect(cursor(for: position, from: Position(x: 3000, y: -800), all: [screen, upperScreen]) == position)
}

@Test("Past two guarded screens, the cursor stops at the upper one")
func cursorStopsAtUpperOfTwoGuardedScreens() {
    let screens = [screen, upperScreen]
    let stopped = cursor(
        for: Position(x: 3000, y: -900),
        from: Position(x: 3000, y: -800),
        guarded: screens,
        all: screens
    )

    #expect(stopped == Position(x: 3000, y: -828))
}

@Test("Holding Cmd lets the cursor pass through", arguments: [604.0, 500.0])
func holdingCmdLetsCursorPassThrough(y: Double) {
    let position = Position(x: 3000, y: y)

    #expect(cursor(for: position, isCmdHeld: true) == position)
}

/// A screen that touches the top edge of `screen` from x = 3000 up to 3600, but not including it.
private func narrowScreenAbove(bottom: Double = 604) -> Screen {
    Screen(frame: Frame(x: 3000, y: bottom - 900, width: 600, height: 900), hasCameraNotch: false)
}

@Test("The cursor passes through where another screen touches the top edge", arguments: [3000.0, 3300.0, 3599.5])
func cursorPassesThroughToScreenAbove(x: Double) {
    let position = Position(x: x, y: 604)

    #expect(cursor(for: position, all: [screen, narrowScreenAbove()]) == position)
}

@Test("The cursor is stopped beside a screen above", arguments: [2999.5, 3600.0])
func cursorIsStoppedBesideScreenAbove(x: Double) {
    let stopped = cursor(for: Position(x: x, y: 604), all: [screen, narrowScreenAbove()])

    #expect(stopped == Position(x: x, y: 612))
}

@Test("A screen above still counts as touching when it's less than 1 point away", arguments: [603.5, 604.5])
func screenLessThanOnePointAwayCountsAsTouching(bottom: Double) {
    let position = Position(x: 3300, y: 605)

    #expect(cursor(for: position, all: [screen, narrowScreenAbove(bottom: bottom)]) == position)
}

@Test("A screen above doesn't count as touching when it's 1 point away")
func screenOnePointAwayDoesNotCountAsTouching() {
    let stopped = cursor(for: Position(x: 3300, y: 605), all: [screen, narrowScreenAbove(bottom: 603)])

    #expect(stopped == Position(x: 3300, y: 612))
}

@Test("The cursor can reach a screen above from the corners they share", arguments: [
    Position(x: 2559.5, y: 600),
    Position(x: 4290, y: 600),
])
func cursorCanReachScreenAboveFromSharedCorners(position: Position) {
    let sameWidthAbove = Screen(frame: Frame(x: 2560, y: -396, width: 1728, height: 1000), hasCameraNotch: false)

    #expect(cursor(for: position, all: [screen, sameWidthAbove]) == position)
}
