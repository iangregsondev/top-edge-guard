import Foundation

/// The lock that stops two copies of the app running at the same time.
enum RunningLock {
    /// Takes the lock until the app ends.
    ///
    /// The file is never closed on purpose: closing it would remove the lock. macOS closes
    /// it when the app ends, however it ends.
    static func take(in folder: URL) throws(OpeningFailure) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch {
            throw .cannotSaveFiles
        }

        let path = folder.appending(path: "running.lock").path(percentEncoded: false)
        let file = open(path, O_RDWR | O_CREAT | O_CLOEXEC, 0o600)
        guard file >= 0 else { throw .cannotSaveFiles }

        guard flock(file, LOCK_EX | LOCK_NB) == 0 else {
            throw errno == EWOULDBLOCK ? .alreadyRunning : .cannotSaveFiles
        }
    }
}
