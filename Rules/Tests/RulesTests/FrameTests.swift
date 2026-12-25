@testable import Rules
import Testing

private let frame = Frame(x: 100, y: 200, width: 50, height: 30)

@Test("A frame contains its left and top edges", arguments: [
    Position(x: 100, y: 200), // top-left corner
    Position(x: 149.5, y: 229.5), // just inside the bottom-right corner
])
func frameContainsPosition(position: Position) {
    #expect(frame.contains(position))
}

@Test("A frame doesn't contain its right and bottom edges, or anything outside", arguments: [
    Position(x: 99.5, y: 210), // left
    Position(x: 120, y: 199.5), // above
    Position(x: 150, y: 210), // right edge
    Position(x: 120, y: 230), // bottom edge
])
func frameDoesNotContainPosition(position: Position) {
    #expect(!frame.contains(position))
}
