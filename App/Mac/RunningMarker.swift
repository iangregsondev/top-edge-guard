import Foundation

/// A file that this copy leaves when it opens. Each copy has its own.
///
/// If it's already there, the last run ended badly, or the app was off because of a problem
/// when it quit. Either way, the app must start switched off.
enum RunningMarker {
    /// Leaves the marker, and returns whether the last run's marker was still there.
    static func leave(in folder: URL) throws(OpeningFailure) -> Bool {
        do {
            try Data().write(to: file(in: folder), options: .withoutOverwriting)
            return false
        } catch CocoaError.fileWriteFileExists {
            return true
        } catch {
            throw .cannotSaveFiles
        }
    }

    /// If this fails, the app starts switched off next time, which is safe.
    static func remove(from folder: URL) {
        try? FileManager.default.removeItem(at: file(in: folder))
    }

    private static func file(in folder: URL) -> URL {
        folder.appending(path: "\(Bundle.main.bundleIdentifier ?? "TopEdgeGuard").marker")
    }
}
