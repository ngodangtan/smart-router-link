# Architecture — BrowserRouter

Read before adding a screen, module or type. Detected facts were filled in by the harness generator on 2026-12-18; lines marked `TODO(human)` are things the code cannot tell us. Keep this file under 120 lines and update it in the same commit as the code it describes: a stale map is worse than no map.

## Shape

- Pattern: unclear
- UI: SwiftUI (3 files)
- State observation: @Observable
- Async: not detected
- Persistence: UserDefaults (`SettingsStore`), JSON export/import (`SettingsBackup`) · Networking: none · Dependency injection: manual / none detected
- Targets: app `BrowserRouter` · unit tests none · UI tests none

## Where things live

| Path | Swift files | Responsibility |
|---|---|---|
| `BrowserRouter/` | 8 | TODO(human) |
| `scripts/` | 1 | TODO(human) |

## No local Swift packages yet

Every test run would need a full app build. Moving pure logic (models, networking, business rules) into a local Swift package gives a feedback loop of seconds (`swift test`) and makes module boundaries compiler-enforced. This is the single most valuable structural change for agent-driven work. Do it as its own feature, never as a side effect.

## Layers and dependency direction

TODO(human): confirm or correct. Detected roles: Router (1), View (1), Store (1).

```
View  →  ViewModel  →  Service / Repository  →  Network / Persistence
```

- A layer may only know the layer to its right.
- Views do not call the network or the database.
- Models are plain values and import neither SwiftUI nor AppKit.

If a rule here matters, make it checkable (a SwiftLint custom rule, a test, or a review-rubric item); see docs/testing.md, "Promoting review feedback".

## Adding a new screen

TODO(human): replace with the real recipe (3–6 steps: which folder, which files, how it is registered in navigation, which test is expected).

## Things that look wrong but are intentional

See `DECISIONS.md`. Check it before "fixing" something surprising.
