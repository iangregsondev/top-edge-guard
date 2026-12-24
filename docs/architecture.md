# Architecture

How TopEdgeGuard is put together, where new code goes, and how it is run and tested.

> **Nothing is decided or built yet, apart from the interface framework, workflow scripts and testing rules below.** Fill in this page as decisions are made, and update it when the code turns out differently.

## Overview

The interface uses SwiftUI, with AppKit only where SwiftUI can't do the job.

The rest isn't decided yet.

## Layout

Not decided yet.

### Where new code goes

Scripts for GitHub workflows go in `.github/scripts/`, with their tests beside them: `ai-label.mjs` is tested by `ai-label.test.mjs`.

Where the app's code goes isn't decided yet.

## Development

Not decided yet.

## Testing

The app's tests use Swift Testing. Use XCTest only for what Swift Testing can't do, such as UI automation and performance tests.

Workflow scripts use Node's built-in test runner, so all you need is Node 22 or later:

```sh
node --test ".github/scripts/*.test.mjs"
```

The `Test scripts` workflow (`.github/workflows/test-scripts.yml`) runs the same command on every PR.

### Tests come first

List the behaviours to test, starting from the issue's acceptance criteria. Then take them one at a time, using red, green, refactor:

1. **Red:** write one test, run it, and check that it fails for the reason you expect. A test that passes straight away, or fails because of a typo, proves nothing.
2. **Green:** write just enough code to make it pass.
3. **Refactor:** tidy up, with all the tests still passing.

Then start again with the next behaviour. Don't write all the tests first: each one teaches you something about the design that can change the next.

For a bug, start with a test that reproduces it.

Generated code, settings and purely visual changes don't need a test first. If anything else isn't worth testing, say why in the PR.

A PR doesn't show which came first, but every change in behaviour needs a test that fails without it, apart from the exceptions above.
