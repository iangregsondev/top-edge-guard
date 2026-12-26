/// Whether the main thread has gone 4 seconds or more without responding.
///
/// The watchdog calls this from its own thread, so it must never wait for the main one.
///
/// Both times come from `SuspendingClock`, which pauses while the Mac is asleep.
public func isFrozen(lastResponse: SuspendingClock.Instant, now: SuspendingClock.Instant) -> Bool {
    lastResponse.duration(to: now) >= .seconds(4)
}
