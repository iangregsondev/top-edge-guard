# Permanent bundle identifier, with a separate one for development

macOS ties the user's settings, permission and "Open at login" to the app's bundle identifier, so changing it later would make everyone set those up again. The installed copy is `com.iangregson.TopEdgeGuard`, for good. The development copy is a separate app, `com.iangregson.TopEdgeGuard.dev`, so that trying out a change can't affect the settings or permission of the copy someone relies on.

## Considered options

- **`io.github.iangregsondev.TopEdgeGuard`** needs no domain, but would be out of date if the account name changed or the repo moved.
- **One identifier for both copies** means giving permission only once, but both would share settings, including the record of how the last run ended.

## Consequences

- Permission is given once for each copy, for as long as its signing certificate stays the same.
- macOS treats the two as unrelated apps and lets both run, so they share a lock that allows only one at a time.
