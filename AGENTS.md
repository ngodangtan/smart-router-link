# AGENTS.md — BrowserRouter

macOS app (not iOS). Swift 5.0, macOS 14.0+. UI: SwiftUI (3 files) with AppKit. Async: not detected.
Architecture: unclear. Build: project `BrowserRouter.xcodeproj`, scheme `BrowserRouter`. Dependencies: none.
This file is a map. Details live in the docs listed below; read only what the task needs.

## Hard constraints (non-negotiable)

1. **Done = the "all tests" command below exits 0.** "The code looks right" is not evidence.
2. **One feature at a time.** Work only on the feature that is `active` for your branch in `feature_list.json`. No drive-by refactors, no "while I'm here".
3. **Keep build output small.** Always pass `-quiet` to `xcodebuild`, run the narrowest test that proves the change, and never read a build log from the top: search it for `error:`.
4. **Never touch** signing, provisioning profiles, `*.entitlements`, bundle identifiers, build settings, or library folders installed by `pod install` (`Pods/`, `Podlocal/`): changes there are overwritten on the next install.
5. **Never edit `project.pbxproj`.** Folders are synchronized: a file created on disk is part of its target automatically.
6. **No new dependencies** (SwiftPM, CocoaPods, anything) without asking the human.
7. **New code:** new screens and views use SwiftUI (wrap AppKit only where SwiftUI cannot do the job); asynchronous code follows the style of the module it lives in (TODO(human): choose one style for new work).
8. **A feature becomes `passing` only after its verification command exited 0** (see Features). Never mark your own work passing on judgement.
9. **No refactoring or polishing until the active feature is `passing`.** Correctness first, then performance, then style.

## Commands

| What | Command |
|---|---|
| Build | `xcodebuild -project BrowserRouter.xcodeproj -scheme BrowserRouter -destination 'platform=macOS' -quiet build` |
| One test (target, class or method) | `xcodebuild -project BrowserRouter.xcodeproj -scheme BrowserRouter -destination 'platform=macOS' -quiet test -only-testing:Target/Class/method` |
| All tests (definition of done) | `xcodebuild -project BrowserRouter.xcodeproj -scheme BrowserRouter -destination 'platform=macOS' -quiet test` |
| Lint changed files | `f=$(git diff --name-only HEAD -- '*.swift'); [ -n "$f" ] && swiftlint lint --fix --quiet $f`, then `f=$(git diff --name-only HEAD -- '*.swift'); [ -n "$f" ] && swiftlint lint --quiet $f` |

There is no test target yet, so both test commands fail with "not currently configured for the test action". Until the human adds one in Xcode, run the build command and report that the tests could not run; do not call the work done or a feature `passing` on the build alone.
Builds take minutes: give build and test commands a 10-minute timeout. The first `error:` is usually the cause; later errors are often consequences.
SwiftLint runs on changed Swift files only; never lint or `--fix` the whole repo, never add `swiftlint:disable`.

## Session start

1. Read your branch's progress file `progress/<branch>.md` (branch from `git branch --show-current`, with `/` replaced by `-`). If it does not exist yet, read `progress/main.md` (the default branch).
2. Skim the headings of `DECISIONS.md`.
3. In `feature_list.json`, continue the feature that is `active` for your branch, or start the next `not_started` one.
4. For work larger than about an hour, fill in `docs/harness/sprint-contract.md` and get it approved first.

Progress files of other branches are removed automatically about 15 days after their last update (`.claude/hooks/progress-cleanup.sh`, run at session start in Claude Code; other tools can run it by hand). Never delete another branch's progress file yourself.

## Features (`feature_list.json`)

- Fields: `id`, `behavior` (what a user can observe), `verification` (the narrowest command that proves it), `state` (`not_started` · `active` · `blocked` · `passing`), `branch`, `evidence`, `notes`.
- **Start:** set `"state": "active"` and `"branch": "<your branch>"`. At most one active feature per branch.
- **Passing:** run the feature's `verification` command. Only if it exits 0, set `"state": "passing"` and `"evidence": {"date": "...", "commit": "...", "command": "..."}`.
- **Blocked:** set `"state": "blocked"` and write why in `notes`.
- **Add:** next free id (`F001`, `F002`, …), one session of work, behavior a user can observe, `"state": "not_started"`.

## Finishing a task

1. Verify the active feature (above).
2. Run the all-tests command.
3. Report to the human. Do **not** touch the progress file or `DECISIONS.md` here: that happens once, at the end of the session (Handoff).

A bug fix or small improvement with no feature entry ends the same way: all tests, report.

## Map

| Read | When |
|---|---|
| `docs/architecture.md` | Before adding a screen, module or type; where things go |
| `docs/conventions.md` | Before writing code in an area you have not touched this session |
| `docs/testing.md` | Before writing or changing tests, or adding an architecture rule |
| `DECISIONS.md` | Before changing an existing design choice |
| `progress/<branch>.md` | Where this branch's work stands |
| `docs/harness/sprint-contract.md` | Before a task larger than about an hour |
| `docs/harness/review-rubric.md` | When reviewing a diff |
| `docs/harness/harness-log.md` | After any failure that better instructions or checks should have prevented |

## If you are stuck

Same error three times: stop. Record what you tried under "Known issues" in your progress file and ask the human. Do not weaken a test, a lint rule or an architecture rule to get green.

## Handoff (once per session, at the end)

Do it only when the human signals the end of the session (`/handoff`, or says "end session", "kết thúc phiên", "bàn giao", or similar), or before you stop because the context window is nearly full. Never after each task or prompt: one session usually holds several requests, and the handoff covers all of them.

1. Update `progress/<branch>.md` (create it with the same headings as `progress/main.md` if missing): "Current state", "Done this session", "Known issues / unverified" (including failing tests), "Next steps" (concrete), "Decisions this session" (`- none` if none).
2. Append each real design decision (chose between approaches, new dependency, new pattern, changed a rule) to `DECISIONS.md` with Why / Rejected / Consequence.
3. Remove debug leftovers. Commit only if the human asked; otherwise end your report by offering to commit code + `feature_list.json` + the progress file + `DECISIONS.md` together.
