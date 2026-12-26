import Foundation
import Rules
import Testing

@Test("The statuses have the same words, in the same order, as the table in docs/architecture.md")
func statusesMatchTheDocs() throws {
    let repo = URL(filePath: #filePath)
        .deletingLastPathComponent() // Rules/Tests/RulesTests
        .deletingLastPathComponent() // Rules/Tests
        .deletingLastPathComponent() // Rules
        .deletingLastPathComponent()
    let page = try String(contentsOf: repo.appending(path: "docs/architecture.md"), encoding: .utf8)

    let section = try #require(page.components(separatedBy: "\n### Status\n").dropFirst().first)
    let table = section.split(separator: "\n").drop { !$0.hasPrefix("|") }.prefix { $0.hasPrefix("|") }
    let words = table.dropFirst(2).map { row in // The first two rows are the headings.
        row.split(separator: "|")[0].trimmingCharacters(in: .whitespaces)
    }

    #expect(Status.allCases.map(\.rawValue) == words)
}

@Test("When more than one status fits, the first in the table is shown", arguments: [
    (check: makeCheck(hasPermission: false, isScreenFilled: false, appInFront: "com.apple.systempreferences"),
     status: Status.needsPermission),
    (check: makeCheck(isScreenFilled: false, appInFront: "com.apple.systempreferences"),
     status: .waitingForFilledScreen),
    (check: makeCheck(appInFront: "com.apple.systempreferences"),
     status: .pausedForSystemSettings),
])
func showsTheFirstStatusThatFits(check: Check, status: Status) {
    // In this mode, "waiting for you to use Windows App" fits as well.
    let (rules, _) = MouseRules.open(with: check, mode: .onlyWhileUsing)

    #expect(rules.status == status)
}
