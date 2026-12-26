/// Why the app can't open.
enum OpeningFailure: Error {
    case alreadyRunning
    case cannotSaveFiles
}
