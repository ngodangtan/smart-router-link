# Conventions — BrowserRouter

Rules an agent cannot infer from one file. Every rule states why it exists, when it applies, and when it can be deleted; a rule without those three is noise and should be removed. Keep this file under 100 lines. Before adding a rule, ask whether it can be a lint rule or a test instead: enforced beats written.

## Stack (detected 2026-12-18)

- Swift 5.0, minimum macOS 14.0
- Frameworks most imported: AppKit, Foundation, SwiftUI, UniformTypeIdentifiers, Observation
- Third-party: none
- Test frameworks: none yet

## Rules for new code

### R1. UI framework
- Rule: new screens and views use SwiftUI (wrap AppKit only where SwiftUI cannot do the job).
- Why: the codebase currently has SwiftUI for all views, with AppKit for panels, app events and launching browsers; mixing styles inside one feature doubles what a reader must know.
- Applies: any new screen or view. Existing screens keep their framework unless the task is a migration.
- Expires: when the minority framework is gone.

### R2. Asynchronous code
- Rule: asynchronous code follows the style of the module it lives in (TODO(human): choose one style for new work).
- Why: current usage is not detected. One style per module keeps cancellation and threading understandable.
- Applies: new types and new functions. Do not convert existing code as a side effect.
- Expires: never, unless the team changes direction (record it in DECISIONS.md).

### R3. Dependencies
- Rule: no new third-party dependency without the human's approval.
- Why: each one adds build time, licence and supply-chain surface, and agents add them too readily.
- Applies: always.

### R4. Errors and logging
- Rule: TODO(human): how are errors surfaced to the user, and what is logged? Use `Logger(subsystem: "local.browserrouter.BrowserRouter", category: ...)` rather than `print` so runtime logs can be filtered by subsystem.
- Why: `print` output is unstructured and cannot be filtered.
- Applies: new code.

### R5. Naming and file layout
- Rule: TODO(human): type suffixes in use are Router (1), View (1), Store (1). State which are required for which kind of type, and one type per file or not.

### R6. Accessibility identifiers
- Rule: every control a UI test must find gets an `accessibilityIdentifier` of the form `screen.element` (for example `login.submitButton`).
- Why: UI tests that find elements by visible text break on every copy change and every localisation.
- Applies: any screen covered or about to be covered by a UI test.

## Things the code cannot tell you

TODO(human): list the rules that live only in people's heads. Examples to consider: API environments and how to switch; feature flags; analytics events that must not change; localisation process; screens that are frozen; minimum device or orientation support; anything legal or App Review related.
