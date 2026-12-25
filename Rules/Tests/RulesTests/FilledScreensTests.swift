import Rules
import Testing

private let screen = Screen(frame: Frame(x: 0, y: 0, width: 2560, height: 1440), hasCameraNotch: false)
private let notchScreen = Screen(frame: Frame(x: 2560, y: 604, width: 1728, height: 1117), hasCameraNotch: true)

private func windowsAppWindow(_ frame: Frame) -> AppWindow {
    AppWindow(frame: frame, owner: "com.microsoft.rdc.macos")
}

@Test("A window exactly over a screen fills it")
func windowExactlyOverScreenFillsIt() {
    let window = windowsAppWindow(screen.frame)

    #expect(filledScreens(in: [screen], by: [window]) == [screen])
}

@Test("A window stretched over two screens fills both")
func windowStretchedOverTwoScreensFillsBoth() {
    let leftScreen = Screen(frame: Frame(x: -2560, y: 0, width: 2560, height: 1440), hasCameraNotch: false)
    let window = windowsAppWindow(Frame(x: -2560, y: 0, width: 5120, height: 1440))

    #expect(filledScreens(in: [leftScreen, screen], by: [window]) == [leftScreen, screen])
}

@Test("A window less than 1 point short on every side still fills the screen")
func windowLessThanOnePointShortFillsScreen() {
    let window = windowsAppWindow(Frame(x: 0.5, y: 0.5, width: 2559, height: 1439))

    #expect(filledScreens(in: [screen], by: [window]) == [screen])
}

@Test("A window 1 point short on any side doesn't fill the screen", arguments: [
    Frame(x: 1, y: 0, width: 2559, height: 1440), // left
    Frame(x: 0, y: 1, width: 2560, height: 1439), // top
    Frame(x: 0, y: 0, width: 2559, height: 1440), // right
    Frame(x: 0, y: 0, width: 2560, height: 1439), // bottom
])
func windowOnePointShortDoesNotFillScreen(frame: Frame) {
    #expect(filledScreens(in: [screen], by: [windowsAppWindow(frame)]).isEmpty)
}

@Test("Two windows that cover half a screen each don't fill it")
func twoHalvesDoNotFillScreen() {
    let leftHalf = windowsAppWindow(Frame(x: 0, y: 0, width: 1280, height: 1440))
    let rightHalf = windowsAppWindow(Frame(x: 1280, y: 0, width: 1280, height: 1440))

    #expect(filledScreens(in: [screen], by: [leftHalf, rightHalf]).isEmpty)
}

@Test("A window 45 points below the top fills a screen with a camera notch")
func windowBelowNotchFillsScreen() {
    let window = windowsAppWindow(Frame(x: 2560, y: 649, width: 1728, height: 1072))

    #expect(filledScreens(in: [notchScreen], by: [window]) == [notchScreen])
}

@Test("A window more than 45 points below the top doesn't fill a screen with a camera notch")
func windowTooFarBelowNotchDoesNotFillScreen() {
    let window = windowsAppWindow(Frame(x: 2560, y: 649.5, width: 1728, height: 1071.5))

    #expect(filledScreens(in: [notchScreen], by: [window]).isEmpty)
}

@Test("A window 45 points below the top doesn't fill a screen without a camera notch")
func windowBelowTopDoesNotFillScreenWithoutNotch() {
    let window = windowsAppWindow(Frame(x: 0, y: 45, width: 2560, height: 1395))

    #expect(filledScreens(in: [screen], by: [window]).isEmpty)
}

@Test("A camera notch allows no gap on the other sides", arguments: [
    Frame(x: 2561, y: 604, width: 1727, height: 1117), // left
    Frame(x: 2560, y: 604, width: 1727, height: 1117), // right
    Frame(x: 2560, y: 604, width: 1728, height: 1116), // bottom
])
func notchAllowsNoGapOnOtherSides(frame: Frame) {
    #expect(filledScreens(in: [notchScreen], by: [windowsAppWindow(frame)]).isEmpty)
}

@Test("A window from another app, or with an unknown owner, never fills a screen", arguments: [
    "com.apple.Safari",
    nil,
])
func windowFromAnotherAppDoesNotFillScreen(owner: String?) {
    let window = AppWindow(frame: screen.frame, owner: owner)

    #expect(filledScreens(in: [screen], by: [window]).isEmpty)
}

@Test("Another app's window doesn't count, even with a small Windows App window on the same screen")
func smallWindowsAppWindowDoesNotMakeAnotherAppCount() {
    let safari = AppWindow(frame: screen.frame, owner: "com.apple.Safari")
    let small = windowsAppWindow(Frame(x: 100, y: 100, width: 800, height: 600))

    #expect(filledScreens(in: [screen], by: [safari, small]).isEmpty)
}

@Test("Another app's window doesn't stop a Windows App window from filling the screen")
func anotherAppDoesNotStopWindowsAppFillingScreen() {
    let safari = AppWindow(frame: Frame(x: 100, y: 100, width: 800, height: 600), owner: "com.apple.Safari")

    #expect(filledScreens(in: [screen], by: [safari, windowsAppWindow(screen.frame)]) == [screen])
}
