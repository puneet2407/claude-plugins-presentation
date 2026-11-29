---
name: review
description: Review the current branch's diff against the project's CLAUDE.md conventions. Lists bugs first, style violations second, with file, line, and a suggested fix for each finding. Use when asked to review a branch, a pull request, or recent changes.
---

Review the changes on the current branch.

## Steps

1. Determine the diff to review. Default to the merge base with `main`:

   ```bash
   git diff main...HEAD
   git diff --stat main...HEAD
   ```

   If the user names a different base ref or PR, use that instead.

2. Read `CLAUDE.md` at the repo root. Every convention in it is a rule the
   review must check — naming style, error handling, test style, and the hard
   rules (for example: no unused variables, no `console.log`, no `any`).

3. Delegate the detailed read to the `team-dev-toolkit:reviewer` subagent,
   passing it the diff and the relevant CLAUDE.md rules. If delegation is not
   available, do the review yourself.

4. Report findings in this order:

   **Bugs first** — anything that produces a wrong result, crashes, or breaks
   an existing behavior. For each: file, line number, what is wrong, and a
   suggested fix.

   **Style and convention violations second** — broken CLAUDE.md rules,
   readability issues, missing tests for new behavior. Same format:
   file, line, rule broken, suggested fix.

5. End with a one-line verdict: `approve`, `approve with comments`, or
   `request changes`, and say why in one sentence.

## Rules for the review itself

- Cite real line numbers from the diff, not guesses.
- Do not report issues in unchanged code.
- If the diff is empty, say so and stop.
- Keep the report short: one line per finding, details only when needed.
