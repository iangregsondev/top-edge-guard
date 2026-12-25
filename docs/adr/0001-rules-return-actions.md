# The rules take events and return actions

An early prototype probably left a Mac unable to click, and the likely cause was the order in which things happened, not a single wrong decision. So every decision lives in a Swift package that never touches the mouse, screens or permission: it takes an event, such as "the permission changed", and returns actions, such as "let go of the mouse", for the app to carry out. Tests can then play through any order of events in milliseconds, and they run without opening the app, so they can never hold a real mouse.

## Considered options

- **The rules call macOS through protocols, with fakes in tests.** This is more common, but the fakes have to be written and kept accurate, and a wrong one hides the ordering mistakes we most want to catch.
- **The rules live inside the app target.** This is simpler to set up, but its tests usually open the app, and nothing keeps macOS calls out of the rules.

## Consequences

- A new feature often needs a new event, a new action and the code that carries it out.
- The current time arrives with each event. The rules never read a clock or wait.
- The code that carries out the actions has no automated tests for now, so it stays small and is checked by hand.
- A few rules are plain calculations, such as where the cursor may go. The same input always gives the same answer, so they can't get the order wrong, and they still never touch macOS.
