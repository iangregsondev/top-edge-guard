/// Where a screen or window is, and how big it is, in points.
///
/// Measured from the top-left corner of the main screen, as Core Graphics does, so a
/// smaller `y` is higher up. Never pass in a frame from `NSScreen`, which measures
/// from the bottom-left.
public struct Frame: Equatable, Sendable {
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double

    var right: Double { x + width }
    var bottom: Double { y + height }

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// Includes the left and top edges, but not the right and bottom ones, so a position
    /// is never on two screens that sit side by side or one above the other.
    func contains(_ position: Position) -> Bool {
        spans(x: position.x) && position.y >= y && position.y < bottom
    }

    func spans(x position: Double) -> Bool {
        position >= x && position < right
    }

    /// The same position if it's between the left and right edges, or the closest one that is.
    func nearestX(to position: Double) -> Double {
        min(max(position, x), right.nextDown)
    }
}
