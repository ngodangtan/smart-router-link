# Harness log

When an agent run goes wrong, the first question is not "which better model?" but "what was the agent missing?". Record each failure here, attribute it to one layer, and fix that layer so the same failure cannot happen again. After a few entries the weakest layer is obvious.

Layers:
1. **Task** — the request or the feature's behavior/verification was vague
2. **Context** — a rule or fact was not in the repo (or was buried, or stale)
3. **Environment** — tools, dependencies, config
4. **Verification** — nothing checked it, or the check could not see the defect
5. **State** — the session did not know what earlier sessions did or decided

| Date | What went wrong | Layer | Harness fix (file changed) |
|---|---|---|---|
| | | | |

Two numbers worth tracking each week:
- **False "done"**: times an agent claimed done and it was not. Should fall towards zero.
- **Rebuild minutes**: time from session start to the first useful edit. Should stay under about 3.

Review this file monthly. Delete rules and docs that no longer prevent anything: a harness rots like code does.
