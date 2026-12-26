import Rules
import Testing

@Test("The app counts as frozen once the main thread hasn't responded for 4 seconds", arguments: [
    (silence: Duration.zero, expected: false),
    (silence: .milliseconds(3_999), expected: false),
    (silence: .seconds(4), expected: true),
    (silence: .seconds(60), expected: true),
])
func frozenAfterFourSeconds(silence: Duration, expected: Bool) {
    let lastResponse = SuspendingClock().now
    let now = lastResponse.advanced(by: silence)

    #expect(isFrozen(lastResponse: lastResponse, now: now) == expected)
}
