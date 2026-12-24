# Review rubric

Score every dimension with evidence (a file and line, or a command and its result). A or B in all four is an approval; any C or D is "changes required". "Feels fine" is not a score.

| Dimension | A | B | C | D |
|---|---|---|---|---|
| **Correctness** | Feature verification and the full tests pass; edge cases in the contract are handled | They pass; an edge case outside the contract is unhandled and noted | Main flow works but a contracted case fails | Does not build, or the verification fails |
| **Scope** | Only files in the contract changed | Small necessary extras, each explained | Unrelated changes mixed in | Refactoring or reformatting beyond the task; feature marked passing without a passing verification |
| **Architecture** | Follows docs/architecture.md and conventions; lint passes on changed files | Minor deviation, noted | A layer rule is broken, or a second way of doing an existing thing is introduced | New dependency, or signing/build settings touched |
| **Tests** | New behaviour has a test that fails without the change; no sleeps, no shared state | Main path tested, an edge case missing | Tests exist but assert nothing meaningful | No test, or an existing test was weakened or deleted |

For UI changes also check, from a screenshot of the running app: text is not clipped or overlapping, the layout holds at the smallest window size, dark mode is readable, and new controls have accessibility identifiers.

Questions the reviewer must answer explicitly:
1. Did you run the verification yourself, and what did it print?
2. What is the most likely way this breaks in production?
3. Which changed lines are not covered by any test?
