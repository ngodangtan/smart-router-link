# Design decisions

Append-only. Record a decision when a later session could plausibly undo it without knowing why.
If a decision is replaced, add a new entry that names the one it supersedes.

Format:

    ## YYYY-MM-DD: <decision in one line>
    - Why: <the reason>
    - Rejected: <alternatives considered and why not>
    - Consequence: <what code must or must not do because of this>

## 2026-12-18: Build and test output is kept small
- Why: raw xcodebuild output is thousands of lines; one unfiltered build can consume most of an agent's context
- Rejected: reading full logs and trusting the agent to skim (not reliable, and expensive)
- Consequence: always pass `-quiet`, run the narrowest test first, and search logs for `error:` instead of reading them

## 2026-12-18: A feature is passing only when its verification command passes
- Why: an agent that can mark its own work `passing` on judgement will do so too early
- Rejected: "looks done" reviews without running anything
- Consequence: set `passing` only after the feature's `verification` exited 0, and record the evidence (date, commit, command)

## 2026-12-18: Progress is tracked per branch
- Why: one shared progress file conflicts whenever two branches are in flight, and mixes unrelated work
- Rejected: a single PROGRESS.md (merge conflicts); keeping progress out of git (no handoff across machines or people)
- Consequence: each branch writes `progress/<branch>.md`; files untouched for about 15 days are removed automatically by `.claude/hooks/progress-cleanup.sh`
