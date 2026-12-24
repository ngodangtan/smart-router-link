@AGENTS.md

# Claude Code: model routing

The main session (Opus 5.5, effort medium) is for thinking: understanding the problem, designing the solution, writing precise specs, reviewing results. Everything bulky goes to Haiku subagents, which work in their own context and return a short report.

| Work | Who | How to ask |
|---|---|---|
| Finding code, reading several files, "where/how is X done" | `Explore` (Haiku) | One precise question. Say what to return (paths + line numbers + a 1-line finding each). |
| Applying a change you have already designed | `ios-editor` (Haiku) | Give an exact spec: files, symbols, the change, what must not change, and the command that proves it. |
| SwiftLint issues left after the lint autofix (not structural ones) | `ios-lint-fixer` (Haiku) | Give the files. Structural issues (too long, too complex, naming) you handle yourself. |
| A build or test failure whose first `error:` does not show the cause | `ios-log-reader` (Haiku) | Say which command failed, where its output is, and what you already know. |
| Independent review before marking a large or risky feature passing | `ios-reviewer` (Opus, effort medium, fresh context) | Give the feature id and the contract, not your opinion of the work. |

Do it yourself when delegating costs more than it saves: running one build or test command (with `-quiet`), reading one known file or section, a single-spot edit under about 20 lines.

Rules for delegation:
- A subagent sees nothing of this conversation. Its prompt must stand alone: goal, exact paths and symbols, constraints, report format.
- Never ask a subagent to make a design decision. If `ios-editor` reports the spec is ambiguous, decide, then re-delegate.
- After `ios-editor` reports, look at `git diff --stat` and run the build or the narrowest test yourself before trusting it.
- Do not paste subagent reports, logs or file contents back into the conversation; state the conclusion.

Handoff is yours, never a subagent's: only the main session knows what was decided and why. It happens once, when the human ends the session (`/handoff` or "end session" / "bàn giao"), not after each request. Then update the progress file and `DECISIONS.md` for the whole session, keep it short, then finish.

When about 60% of the context window is used: finish the current step, do the handoff, and continue in a fresh session.
