# Architecture

How TopEdgeGuard is put together, where new code goes, and how it is run and tested.

> **Nothing is decided or built yet, apart from the testing rules below.** Fill in this page as decisions are made, and update it when the code turns out differently.

## Overview

Not decided yet.

## Layout

Not decided yet.

### Where new code goes

Not decided yet.

## Development

Not decided yet.

## Testing

The test tools aren't decided yet.

### Tests come first

List the behaviours to test, starting from the issue's acceptance criteria. Then take them one at a time, using red, green, refactor:

1. **Red:** write one test, run it, and check that it fails for the reason you expect. A test that passes straight away, or fails because of a typo, proves nothing.
2. **Green:** write just enough code to make it pass.
3. **Refactor:** tidy up, with all the tests still passing.

Then start again with the next behaviour. Don't write all the tests first: each one teaches you something about the design that can change the next.

For a bug, start with a test that reproduces it.

Generated code, settings and purely visual changes don't need a test first. If anything else isn't worth testing, say why in the PR.

A PR doesn't show which came first, but every change in behaviour needs a test that fails without it, apart from the exceptions above.
