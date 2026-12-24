# TopEdgeGuard

## Workflow

For every change to files in this repo:

1. Open a GitHub issue first.
2. Check the issue is labelled `ready-for-agent` or `ready-for-human`. If it has neither, stop and tell the maintainer. See `docs/agents/triage-labels.md`.
3. Work in a worktree, on a branch from `origin/main` numbered after the issue, such as `chore/1-short-name`. When work starts, assign the issue: `gh issue edit <n> --add-assignee @me`.
4. Leave changes uncommitted until the maintainer has reviewed them. Commit, push and open a PR only after they say so. Assign the PR too: `gh pr create --assignee @me`.

If you don't have permission to assign, start only once the maintainer has assigned the issue to you, and leave out `--assignee @me`.

Small wording fixes, such as typos and broken links, don't need an issue. Skip steps 1 and 2, and leave the number out of the branch name, such as `docs/fix-typo`. The PR fails the `Issue approved` check until it's labelled `no-issue-needed`: suggest the label to the maintainer, and add it only after they agree.

## Architecture

Read `docs/architecture.md` before writing code or deciding where a file goes. If a change makes it wrong, update it in the same PR.

## Tests

Write the test first, one behaviour at a time: run it and see it fail for the expected reason, then write the code that makes it pass. Never write all the tests up front, or the code before its test. See "Tests come first" in `docs/architecture.md` for the steps and the few exceptions.

## Swift

Build the interface with SwiftUI. Use AppKit only where SwiftUI can't do the job. Don't use UIKit.

Load the matching skill before you start:

| Work | Skill |
| --- | --- |
| Writing or changing Swift tests (always required) | `swift-testing-expert:swift-testing-expert` |
| SwiftUI views, state and performance | `swiftui-expert:swiftui-expert-skill` |
| Async code, actors, `Sendable` and data races | `swift-concurrency:swift-concurrency` |
| Core Data, if the app uses it | `core-data-expert:core-data-expert` |
| Slow Xcode builds | `xcode-build-skills:xcode-build-orchestrator` |

If a skill disagrees with this repo's docs, including this file, the repo's docs win.

The skills come from the plugins in `.claude/settings.json`, which turns them on and keeps them updated, but doesn't install them. If one is missing, stop and ask the user to install its plugin, using the names in that file:

1. In the main checkout, pull `main`. Run the commands below there too.
2. Add the marketplace: `claude plugin marketplace add <repo> --scope project`.
3. Install the plugin: `claude plugin install <plugin>@<marketplace> --scope project`.
4. Start a new chat.

## Agent skills

### Issue tracker

Issues and specs live in this repo's GitHub Issues, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `wontfix`. Read `docs/agents/triage-labels.md` before opening, labelling or closing an issue, after merging a PR that closes one, or before suggesting what to work on next.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root, created when first needed. See `docs/agents/domain.md`.
