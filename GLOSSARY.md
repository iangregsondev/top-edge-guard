# TopEdgeGuard

TopEdgeGuard stops the Mac menu bar dropping down over full-screen remote desktops in Windows App. These are the words we use for how it does that.

## Language

### Guarding

**Filled screen**:
A screen that one Windows App window covers completely, apart from a small gap allowed beside a camera notch. Whether it's also a **guarded screen** depends on the **mode**.
_Avoid_: Full screen, covered screen

**Guarded screen**:
A screen that is filled by a Windows App window and whose **top edge** is protected at the moment. Each screen is guarded separately.
_Avoid_: Protected display, active screen

**Top edge**:
The strip along the top of a **guarded screen** that the cursor is kept out of. Its height is the **distance**.
_Avoid_: Hot zone, menu bar area

**Distance**:
How close to the top of a **guarded screen** the cursor may get, in points.
_Avoid_: Gap, offset, margin

**Mode**:
The user's choice of when a screen filled by Windows App is guarded: "Only while I'm using it" or "Always, even if I'm using another app".
_Avoid_: Active mode, front mode, running mode

**Pass through**:
To reach the **top edge** on purpose, by holding Cmd or because another screen sits directly above.
_Avoid_: Bypass, override

### Controlling the mouse

**Permission**:
The user's consent, given in System Settings, for the app to change mouse movements. macOS calls it Accessibility permission, though the name of its page varies.
_Avoid_: Trust, access, authorisation

**Permission window**:
The window that explains why the app needs **permission** and what it never does, before macOS asks. It changes to "You're all set" once permission is given.
_Avoid_: Permission screen, onboarding, prompt

**Hold the mouse**:
To be in a position to change mouse movements. While the app holds the mouse, every movement waits for the app's answer.
_Avoid_: Grab, capture, hook, tap

**Let go**:
To stop **holding the mouse** completely, so that the app can't affect it.
_Avoid_: Release, disable

### Being on or off

**Enabled**:
The user's choice that the app should work. An enabled app may still not be **holding the mouse**, for example when no screen is guarded.
_Avoid_: Active, running

**Status**:
The one line that tells the user whether they're protected, and why not if they aren't. It starts with "On" only if the app can work, and says "paused" when the app has **let go** for a short time.
_Avoid_: State, message

**Bad ending**:
An end to the app that wasn't a **normal quit**, such as a freeze, a forced quit or a forced restart. The app starts switched off afterwards.
_Avoid_: Crash, unclean shutdown

**Problem**:
A reason for being switched off that the user didn't choose: macOS stopped the app, macOS refused to let it start, or the last run had a **bad ending**. It lasts until the user chooses **Enabled**. Losing the **permission** isn't one.
_Avoid_: Error, failure, fault

**Normal quit**:
An end to the app that was chosen or planned, including quitting because the **permission** was lost.
_Avoid_: Clean exit, termination

### Copies of the app

**Installed copy**:
The app that someone uses every day, put in Applications by the installer.
_Avoid_: Production build, release build

**Development copy**:
A separate app named "TopEdgeGuard Dev", with its own settings and **permission**, used to try changes.
_Avoid_: Debug build, test app
