# Progress: main

One file per branch: `progress/<branch>.md` (with `/` replaced by `-`). This one is for the default branch.
Rewritten at the end of every task. A snapshot of now, not a history: git log is the history.
Progress files of other branches are removed automatically about 15 days after their last update.

## Current state
- Updated: 2026-12-18
- Active feature: none
- Tests: not run yet since the harness was set up

## Done this session
- Agent harness set up (AGENTS.md, CLAUDE.md, subagents, docs, feature list)

## Known issues / unverified
- `TODO(human)` markers remain in docs/architecture.md and docs/conventions.md
- No unit-test target: the test command can only prove that the app builds
- none else known

## Next steps
1. Resolve the `TODO(human)` items in docs/
2. Add the first three to five features to `feature_list.json`

## Decisions this session
- none yet (the setup decisions are already in DECISIONS.md)
