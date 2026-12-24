# Testing and verification — BrowserRouter

"Done" is a property of the running system, not of the diff. Verification has three layers; a failed layer stops the run, and a skipped layer means not done.

| Layer | Proves | Command | Cost |
|---|---|---|---|
| 1. Static | It follows the rules and compiles | lint on changed files, build: `xcodebuild -project BrowserRouter.xcodeproj -scheme BrowserRouter -destination 'platform=macOS' -quiet build` | seconds to a few minutes |
| 2. Behaviour | Units do what they should | `xcodebuild -project BrowserRouter.xcodeproj -scheme BrowserRouter -destination 'platform=macOS' -quiet test` | NOT AVAILABLE: no unit-test target |
| 3. System | The real app works end to end | launch the app on this Mac + screenshot | NOT AVAILABLE: no UI-test target |

Layers 1–2 are the definition of done. Layer 3 is required when a change touches UI, navigation, or more than one module. Unit tests mock their neighbours, so they cannot see mismatched interfaces, state that fails to propagate, or configuration that only exists in the real app. Only layer 3 can.

Always keep `-quiet`: without it one build prints thousands of lines.

## Targets

- Unit tests: none (0 XCTest files, 0 Swift Testing files)
- UI tests: none
- Host-testable packages: none
- New tests use: TODO(human): choose XCTest or Swift Testing

## Running one thing

```
xcodebuild -project BrowserRouter.xcodeproj -scheme BrowserRouter -destination 'platform=macOS' -quiet test -only-testing:Target/Class/method
```

`-only-testing:` takes a target, `Target/Class` or `Target/Class/method`. A feature's `verification` in feature_list.json should be exactly such a command: the narrowest one that proves the behaviour.

## Writing tests an agent can trust

- Name the behaviour, not the method: `testRefreshKeepsOldItemsWhenOffline`.
- One reason to fail per test. Assert on outcomes the user would notice.
- No sleeps. Await the async call or use an expectation.
- No shared mutable state between tests; a test that only passes in isolation is a bug in the test.
- A bug fix starts with a test that fails for that bug.
- Never delete or loosen a failing test to get green. If the test is wrong, say why in the commit message.

## UI tests

- Find elements by `accessibilityIdentifier` (`screen.element`), never by visible text.
- Cover the few flows that must never break (launch, sign-in, the main task of the app), not every screen.
- Launch with arguments that select stub data so the test does not depend on the network. TODO(human): document the launch arguments this app supports.

## Reading failures

Fix the first `error:` first; later errors are often consequences. Never read a whole build log: grep it for `error:`, `failed (` or `recorded an issue`. In Claude Code, hand anything deeper to the `ios-log-reader` subagent instead of opening a log.

## Promoting review feedback

When the same mistake is corrected a second time, stop correcting it by hand and make it impossible:

1. Write the rule as a SwiftLint custom rule (in `.swiftlint.yml`) or as a test.
2. Give it a message with three parts, because the reader is an agent that will act on it literally:
   WHAT is wrong, WHY the rule exists, and the concrete FIX.
3. A new rule must pass on the current code, or the existing violations are fixed in the same commit.
4. Note it in `docs/harness/harness-log.md`.

Each promoted rule is a mistake that can never be merged again. This is how the harness gets stronger over time.
