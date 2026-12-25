import Foundation
import Testing

@Test("The rules import only what is allowed")
func rulesImportOnlyWhatIsAllowed() throws {
    // Add to this only after checking that it can't show anything or control the Mac.
    let allowed: Set<Substring> = ["Foundation"]

    // For example: "import A", "public import A", "@preconcurrency import A" or "import class A.B".
    let importStatement = #/
        ^\s*
        (?:@\w+(?:\(.*?\))?\s+)*
        (?:(?:public|package|internal|fileprivate|private)\s+)?
        import\s+
        (?:(?:struct|class|enum|protocol|typealias|func|let|var)\s+)?
        (?<module>\w+)
    /#

    let sources = URL(filePath: #filePath)
        .deletingLastPathComponent() // Rules/Tests/RulesTests
        .deletingLastPathComponent() // Rules/Tests
        .deletingLastPathComponent() // Rules
        .appending(path: "Sources")
    let files = try FileManager.default
        .subpathsOfDirectory(atPath: sources.path(percentEncoded: false))
        .filter { $0.hasSuffix(".swift") }
    try #require(!files.isEmpty, "Found no Swift files to check")

    for file in files {
        let code = try String(contentsOf: sources.appending(path: file), encoding: .utf8)
        for statement in code.split(whereSeparator: { $0.isNewline || $0 == ";" }) {
            guard let match = statement.firstMatch(of: importStatement) else { continue }
            #expect(allowed.contains(match.module), "\(file) must not import \(match.module)")
        }
    }
}
