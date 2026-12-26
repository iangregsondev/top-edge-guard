import Rules
import Testing

@Test("The text saved for each mode never changes", arguments: [
    (mode: Mode.always, text: "always"),
    (mode: .onlyWhileUsing, text: "onlyWhileUsing"),
])
func savesTheModeAsText(mode: Mode, text: String) {
    #expect(mode.rawValue == text)
}

@Test("Saved text becomes a mode, and anything unknown becomes \"Always\"", arguments: [
    (text: "always", mode: Mode.always),
    (text: "onlyWhileUsing", mode: .onlyWhileUsing),
    (text: "somethingElse", mode: .always),
    (text: nil, mode: .always), // A new install has nothing saved.
] as [(text: String?, mode: Mode)])
func readsTheSavedMode(text: String?, mode: Mode) {
    #expect(Mode(saved: text) == mode)
}

@Test("The text saved for each reason never changes", arguments: [
    (reason: OffReason.stoppedByMacOS, text: "stoppedByMacOS"),
    (reason: .couldNotStart, text: "couldNotStart"),
    (reason: .endedBadly, text: "endedBadly"),
    (reason: .chosenByUser, text: "chosenByUser"),
])
func savesTheReasonAsText(reason: OffReason, text: String) {
    #expect(reason.savedText == text)
}

@Test("Saved text becomes a reason, and anything unknown still means switched off", arguments: [
    (text: "stoppedByMacOS", reason: OffReason.stoppedByMacOS),
    (text: "couldNotStart", reason: .couldNotStart),
    (text: "endedBadly", reason: .endedBadly),
    (text: "chosenByUser", reason: .chosenByUser),
    (text: "somethingElse", reason: .chosenByUser),
    (text: "", reason: .chosenByUser),
    (text: nil, reason: nil), // Nothing saved means the app is on.
] as [(text: String?, reason: OffReason?)])
func readsTheSavedReason(text: String?, reason: OffReason?) {
    #expect(OffReason(saved: text) == reason)
}
