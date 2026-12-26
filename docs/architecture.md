# Architecture

How TopEdgeGuard is put together, where new code goes, and how it is run and tested.

> **The app never holds the mouse yet.** So far there are all the rules, the regular check, the menu, the permission window, the saved settings, the lock and the marker. The status can say "On" while nothing is protected, and can take about half a second to notice that a different app came to the front. The rest of this page describes the design we agreed. Update it when the code turns out differently.

## Overview

TopEdgeGuard is a menu bar app for macOS 27 and later. While Windows App fills a screen, it changes the position in each mouse movement so the cursor stops just short of the top. This keeps the menu bar from dropping down over the remote desktop, apart from the exceptions under [What is guarded](#what-is-guarded).

[`GLOSSARY.md`](../GLOSSARY.md) defines the words used here, and [`adr/`](adr/) explains the decisions that are hard to undo.

The code has three parts:

| Part | What it does | What it must not do |
| --- | --- | --- |
| **Rules** | Makes every decision. Most rules take an event and return actions, and a few are plain calculations. | Import AppKit or SwiftUI, call macOS, read a clock or wait |
| **Mac layer** | Turns what happens on the Mac into events, and carries out the actions | Make decisions |
| **Interface** | Shows the status and settings, and passes on the user's choices, using SwiftUI | Make decisions, or talk to the Mac layer directly |

For example, when macOS reports a permission change, the Mac layer sends that event to the rules. The rules return "let go of the mouse", and the Mac layer does it. See [ADR 0001](adr/0001-rules-return-actions.md).

Four rules are plain calculations instead: which screens Windows App fills, which of those are guarded, where the cursor may go, and whether the app has frozen. The same input always gives the same answer, so the order of events can't affect them. The rules that handle events use the first two. The Mac layer calls the third directly, because every mouse movement waits for the answer. The watchdog calls the fourth from its own thread, so it never waits for a frozen main thread.

The rules that handle events also keep a few things to read at any time: the status and whether the app is enabled, for the interface, and the guarded screens and all screens, for the Mac layer. Both lists always come from the same check.

The interface uses SwiftUI, with AppKit only where SwiftUI can't do the job. We expect to need AppKit for:

- bringing a window to the front
- noticing which app is in front, and which screens have a camera notch
- quitting, and noticing that the app is about to quit
- saying why the app can't open, before SwiftUI starts

SwiftUI's menu bar icon opens the menu with both left and right click, so it doesn't need AppKit.

The app uses the Swift 6 language mode. It isn't sandboxed, because Apple's App Sandbox would give each copy its own private files, and is likely to block changing mouse movements.

## Layout

| Path | What it holds |
| --- | --- |
| `Rules/` | The Swift package for the rules, with its tests in `Rules/Tests/` |
| `App/` | The code that starts the app and passes events and actions between the three parts |
| `App/Mac/` | The Mac layer |
| `App/Interface/` | The menu and windows |
| `App/Resources/` | The app icon and other resources |
| `TopEdgeGuard.xcodeproj` | The Xcode project, committed so the repo opens with no extra tools |
| `Config/` | Build settings, including an example of the signing file that stays on your Mac |
| `scripts/` | Scripts that people run, such as the one that builds the installer |
| `.github/scripts/` | Scripts that GitHub workflows run, with their tests beside them |

A folder is added with its first file, so some of these don't exist yet. Xcode picks up new files in `App/` by itself. Change build settings in `Config/`, not in Xcode's settings editor, which saves them in the project file instead.

### Where new code goes

- **It decides something:** `Rules/`, even if it's one `if`.
- **It calls macOS:** `App/Mac/`.
- **It shows something:** `App/Interface/`. The words of the status line are the exception: the rules choose them, so they can be tested.
- **A GitHub workflow runs it:** `.github/scripts/`. For example, `ai-label.mjs` is tested by `ai-label.test.mjs`.

## What is guarded

- A screen can be guarded when one Windows App window (`com.microsoft.rdc.macos`) covers all of it. Falling short by less than 1 point still counts, because positions can be fractions of a point. On a screen with a camera notch, a gap of up to 45 points at the top still counts.
- The mode decides whether that screen is guarded. "Always, even if I'm using another app" guards it whichever app is in front. "Only while I'm using it" guards it only while Windows App is in front.
- Screens are guarded separately.
- The cursor stops at the chosen distance from the top: 8, 12 or 16 points. A fast movement that would go past the top is stopped there too. 4 points was tried and still let the menu bar drop down.
- Moving and dragging are both stopped. The cursor can still slide sideways.
- Holding Cmd lets the cursor pass through. So does another screen directly above, but only along the part of the edge that the other screen touches.
- The app checks windows, screens and its permission every 0.5 seconds, and as soon as a different app comes to the front. It also checks when it opens, and when the user chooses Enabled or changes the mode. It reads which app owns a window and where the window is, never what's in it.
- It receives mouse movements and drags only, never clicks or keys.

A new install starts enabled, in the mode "Always, even if I'm using another app", at 8 points, with the "Menu bar" icon and "Open at login" off.

If the app doesn't know a saved reason for being off, it stays off and shows "Off". If it doesn't know the saved mode, it uses the one for a new install. The text saved for each reason and mode must never change.

## Safety rules

An early prototype probably left a Mac unable to click until it was restarted. The likely cause was losing its permission while holding the mouse. Never weaken these rules without a new decision from the maintainer:

1. **Hold the mouse only while a screen is guarded,** and never while System Settings is in front. Let go as soon as macOS says it came to the front, with the regular check as a backup. If macOS can't say which app is in front, the app uses the last one it knew.
2. **When any app's permission changes, let go first.** Wait 1 second before checking, and start the wait again if another change arrives. Nothing may hold the mouse during the wait, including the regular check. The first check after that second ends the wait. Earlier ones are ignored, apart from which app is in front.
3. **Quit if the permission is gone and the app has held the mouse since it opened.** This applies even when the app is off. It counts as having held the mouse only once macOS has let it start. This is a normal quit. macOS doesn't document the message about permission changes, so the regular check looks at the permission too.
4. **Never switch back on after a problem.** If macOS stops the app or refuses to start it, the app switches off and says so. Only the user can switch it on again: "off" and the reason are saved until they choose Enabled, even if the app is reopened or the Mac restarts. When macOS stops or refuses it, the app checks its permission again straight away, even during the wait in rule 2. If the permission is gone, that is the cause, so rule 3 applies instead, or the app stays enabled and needs permission if it hasn't held the mouse. A message that macOS stopped the app counts even if it arrives after the app has let go.
5. **Quit if the app freezes.** A watchdog on its own thread ends the app if the main thread doesn't respond for 4 seconds. Time when the Mac is asleep doesn't count, so every time passed to the rules comes from a clock that pauses during sleep.
6. **Start switched off after a bad ending.** The app leaves a marker when it opens and removes it on a normal quit, unless it's off because of a problem. The reason it saved could be lost, for example if the disk is full, so the marker makes sure it still starts off. If the marker is there next time, the app starts switched off, and rule 4 applies. Each copy has its own marker. Restarting, shutting down or logging out normally counts as a normal quit, but ending the app with `kill` doesn't.
7. **Never move the cursor directly.** Only change the position in the mouse event. Moving the cursor made it stick.

Mouse movements are handled on the main thread. That code only does a quick calculation: no files, logging or window checks. If opening a window makes the cursor stutter, the handling could move to its own thread. The watchdog must then check that thread as well as the main one, and the maintainer decides first.

### One copy at a time

Two copies would both change the same mouse movements. When the app opens, it locks `~/Library/Application Support/TopEdgeGuard/running.lock`, which the installed and development copies share, before it touches the marker or the mouse. If the file is already locked, it says that TopEdgeGuard is already running, then closes. macOS removes the lock when the app ends, however it ends.

If the app can't create the lock or the marker, for example because the disk is full, it says that it couldn't open, then closes. Without them, it couldn't notice another copy or a bad ending.

## Interface

- **Menu:** the status, Enabled, Settings, About and Quit. It must open with both left and right click. While permission is needed, "Give Permission…" is just below the status, and opens the permission window or brings it back to the front.
- **Settings:** the status and Enabled again, then the mode, distance, icon, "Open at login" and a reminder about Cmd. Opening the app while it's running shows this window, in case the menu bar icon is hidden.
- **Permission window:** explains why the app needs permission and what it never does, before macOS asks. It appears when the app opens switched on without permission, or is switched on without permission, but not if the permission is removed while the app is running. It has "Not Now" and "Open System Settings", which is the only thing that makes macOS ask. It changes to "You're all set" once permission is given, and back if it's removed. It closes when the app is switched off. It comes to the front when it opens, but not when permission is given, because the user is then in System Settings.
- **About:** the icon, name, version and build number, what the app does, links to the repo and the bug form, the copyright, and a note that Microsoft didn't make it.

### Status

More than one row can fit. Show the first that does, from the top:

| Status | When |
| --- | --- |
| Off: macOS stopped it. Choose Enabled to restart | macOS stopped the app holding the mouse, and the permission was still there |
| Off: couldn't start. Choose Enabled to try again | macOS refused to let it hold the mouse, and the permission was still there. It tries only once. |
| Off: didn't close properly last time. Choose Enabled to restart | After a bad ending, or after a problem if the reason couldn't be saved |
| Off | The user switched it off |
| Needs permission in System Settings | Enabled, but the last check found no permission |
| On: paused for a moment after a permission change | The 1-second wait in safety rule 2 |
| On: keeping the menu bar hidden | Holding the mouse |
| On: waiting for Windows App to fill a screen | Windows App doesn't fill any screen |
| On: paused while System Settings is in front | Safety rule 1 |
| On: waiting for you to use Windows App | It fills a screen, but another app is in front and the mode is "Only while I'm using it" |

## Development

### Copies and signing

| Build | Bundle identifier | Signed with |
| --- | --- | --- |
| **Development copy**, "TopEdgeGuard Dev", from Xcode | `com.iangregson.TopEdgeGuard.dev` | Your Apple Development certificate |
| **Installed copy**, "TopEdgeGuard", from the installer | `com.iangregson.TopEdgeGuard` | The same certificate, until the app is shared |
| **PR check**, on GitHub | None that matters: the build is thrown away | Nothing |

The identifiers are permanent: see [ADR 0002](adr/0002-bundle-identifiers.md).

- The Debug configuration builds the development copy, and Release builds the installed copy. Xcode's Run and Profile both use Debug, so they never touch the installed copy's settings or permission.
- To sign with your certificate, copy `Config/Signing.example.xcconfig` to `Config/Signing.xcconfig` and put in your Apple Team ID. Git ignores that file.
- Without that file the app still builds, but macOS sees every build as a new app, so its permission is lost each time. A build warning says so.
- `.worktreeinclude` lists that file, so tools that support it, such as Orca and Claude Code, copy it from the main checkout into each new worktree.
- Quit the installed copy before you run the development copy.
- Quit the development copy from its menu. Pressing Stop in Xcode, or running it again while it's open, probably counts as a bad ending, so it then starts switched off.
- Xcode runs the app without the debugger by default. Pausing the app in the debugger also pauses the watchdog, which could leave the mouse stuck. Turn the debugger on only while Windows App isn't in full screen.

### Installer

One script in `scripts/` builds, signs and packages the app as a `.pkg`, which puts it in `/Applications`. It stops if there's no certificate, because installing an unsigned build would lose the permission.

The package contains no scripts of ours, because they would run with full control of the Mac. Apple's Installer asks the user to close the app when updating. The app doesn't check for updates.

### Before sharing the app

- Sign it with a Developer ID and have Apple notarise it. This needs a paid Apple Developer membership, and users will probably have to give permission once more.
- Test macOS 26 and 15, then lower the oldest supported version if they pass.
- Add the licence, `GPL-3.0-or-later`, and name it in the README and on the About screen. See [#23](https://github.com/iangregsondev/top-edge-guard/issues/23).

### Known limits

- Windows App's own window is guarded when it fills a screen, even if it shows the list of devices.
- On a screen with a camera notch, a large window that isn't in full screen can count as filling the screen if the Dock is hidden.
- If another screen sits directly above, the cursor can touch the top edge on its way there, so the menu bar may drop down.
- The permission window names the page in System Settings in English, even if macOS uses another language.
- While Windows App is in full screen, the permission window opens on another screen. With only one screen, this hasn't been tested.
- The app can't tell a freeze from a power cut, so it starts switched off after both.
- If the reason for being off couldn't be saved, the status may say that the app didn't close properly last time, even if macOS stopped it or refused to start it. It still starts switched off.
- When it quits because the permission was lost, nothing says so until it's opened again.
- If macOS stops or refuses the app and still reports a permission that has just gone, the app switches off with the wrong reason. It has already let go, so the mouse is safe.

## Testing

The rules' tests use Swift Testing and run without opening the app:

```sh
swift test --package-path Rules
```

The `Build and test` workflow (`.github/workflows/build-and-test.yml`) runs them on every PR, then builds both copies without signing them. It uses the Xcode version named in that file.

The app itself has no automated tests for now, because they would usually have to open it. Anything that makes a decision belongs in the rules, where it's tested, and the rest is checked by hand. If that changes, use Swift Testing, and XCTest only for what Swift Testing can't do, such as UI automation and performance tests.

Workflow scripts use Node's built-in test runner, so all you need is Node 22 or later:

```sh
node --test ".github/scripts/*.test.mjs"
```

The `Test scripts` workflow (`.github/workflows/test-scripts.yml`) runs the same command on every PR.

### Testing by hand

Automated tests show that the rules decide correctly. Only a real mouse can show that macOS does what we expect. These checks go in `docs/hand-tests.md`, which starts with what to do if clicks stop working. Run the relevant ones for a PR that changes the Mac layer, and all of them before installing a new version.

| Safety rule | Automated test | Check by hand |
| --- | --- | --- |
| 1. Hold only while needed | Every combination | Open System Settings while guarding: the status says paused straight away |
| 2 and 3. Permission changes | The full order of events, including the wait | With the development copy, run `sleep 10; tccutil reset Accessibility com.iangregson.TopEdgeGuard.dev` in Terminal. Go straight back to Windows App in full screen and check that the cursor is being stopped. When the 10 seconds are up, the app quits and clicks still work. |
| 4. Stay off after a problem | Stays off until the user chooses Enabled, even after reopening | None: hard to cause safely |
| 5. Quit after a freeze | The 4-second limit | Use the development copy's freeze option: it quits by itself. Put the Mac to sleep and wake it: the app is still running. |
| 6. Start off after a bad ending | Every combination | Force quit and reopen: it's off. Quit normally and reopen: it's still off. Quit normally again, run `defaults delete com.iangregson.TopEdgeGuard.dev offReason` in Terminal and reopen: it's still off, even without the saved reason. Choose Enabled, then restart the Mac normally: it's still on. |
| 7. Never move the cursor | None: check it in review | Move along the top edge while opening each window: no sticking or stutter. Repeat this when a window is added. |

The delay in the permission test matters. If you ran the command straight away, switching to Terminal could already have made the app let go, and the test would pass without testing anything. Opening System Settings always makes it let go.

Also check that the app does its job:

- The menu bar stays hidden while moving and dragging along the top edge, in both modes.
- Holding Cmd lets the cursor reach the menu bar.
- With a screen directly above, the cursor can reach it. Skip this if you can't arrange screens that way.
- With the installed copy running, the development copy says so and closes. The same happens the other way round.
- Without permission, the permission window appears when the app opens, and macOS doesn't ask until "Open System Settings" is chosen. That button opens the right page, with the app in its list. Check this on each new version of macOS, because Apple doesn't document the link to that page.
- The permission window changes to "You're all set" when permission is given, and VoiceOver says so. Return, Esc and Cmd-W work, and VoiceOver reads everything in the window.

The first change that holds a real mouse must already include every safety rule.

### Tests come first

List the behaviours to test, starting from the issue's acceptance criteria. Then take them one at a time, using red, green, refactor:

1. **Red:** write one test, run it, and check that it fails for the reason you expect. A test that passes straight away, or fails because of a typo, proves nothing.
2. **Green:** write just enough code to make it pass.
3. **Refactor:** tidy up, with all the tests still passing.

Then start again with the next behaviour. Don't write all the tests first: each one teaches you something about the design that can change the next.

For a bug, start with a test that reproduces it.

Generated code, settings and purely visual changes don't need a test first. If anything else isn't worth testing, say why in the PR.

A PR doesn't show which came first, but every change in behaviour needs a test that fails without it, apart from the exceptions above.
