import Rules
import Testing

private let filled = [
    Screen(frame: Frame(x: 0, y: 0, width: 2560, height: 1440), hasCameraNotch: false),
    Screen(frame: Frame(x: 2560, y: 604, width: 1728, height: 1117), hasCameraNotch: true),
]

@Test("In the mode \"Always\", every filled screen is guarded, whichever app is in front", arguments: [
    "com.microsoft.rdc.macos",
    "com.apple.Safari",
    nil,
])
func alwaysGuardsEveryFilledScreen(appInFront: String?) {
    #expect(guardedScreens(from: filled, mode: .always, appInFront: appInFront) == filled)
}

@Test("In the mode \"Only while I'm using it\", filled screens are guarded while Windows App is in front")
func onlyWhileUsingGuardsWhileWindowsAppIsInFront() {
    #expect(guardedScreens(from: filled, mode: .onlyWhileUsing, appInFront: "com.microsoft.rdc.macos") == filled)
}

@Test("In the mode \"Only while I'm using it\", nothing is guarded while another app is in front", arguments: [
    "com.apple.Safari",
    nil,
])
func onlyWhileUsingGuardsNothingWhileAnotherAppIsInFront(appInFront: String?) {
    #expect(guardedScreens(from: filled, mode: .onlyWhileUsing, appInFront: appInFront).isEmpty)
}
