# Lab answer key — facilitator only

## Task 1 — install commit-commands

**Expected:** `/plugin install commit-commands@claude-plugins-official`
opens the plugin details; after choosing a scope the summary ends with
"Plugin is now active." or "Run /reload-plugins to apply." The plugin then
appears in `/plugin` → Installed and in `claude plugin list` as
`commit-commands@claude-plugins-official`, status enabled.

**Common mistakes:**

- Typing the command into the shell instead of the Claude Code prompt —
  `/plugin …` only works inside a session. Shell form is
  `claude plugin install commit-commands@claude-plugins-official`.
- Not seeing `/commit` afterwards — it's actually
  `/commit-commands:commit` in current versions (the plugin provides
  `commit`, `commit-push-pr`, `clean_gone`). Both may appear.
- Marketplace missing on a fresh machine — the official marketplace is added
  automatically on first interactive launch; if not,
  `claude plugin marketplace add anthropics/claude-plugins-official`.

**Hints:** have them run `claude plugin details commit-commands` — the
component inventory shows what it added.

## Task 2 — use /commit

**Expected:** Claude analyzes `git status` and the diff, drafts a message
matching repo style (often conventional-commit format), stages relevant
files, commits, and reports the result. It should skip files that look like
secrets (.env etc.).

**Common mistakes:**

- Running it with nothing to commit — have them make an edit first.
- Expecting it to push — `/commit` only commits. `/commit-push-pr` pushes
  and opens a PR but needs `gh` authenticated and an `origin` remote.
- Being surprised it stages files — that's the point; discuss what it chose.

**Hints:** ask "what would you have named this commit?" before running it —
great discussion prompt.

## Task 3 — adapt a prompt

**Expected (any of A/B/C):** output structured like the demo skills —
bugs before style with file:line, a two-sentence root cause, or grouped
release notes. Quality varies; judge effort and iteration, not perfection.

**Common mistakes:**

- Pasting secrets or real client data — stop and redirect to sample data.
- Running on a huge repo and waiting — suggest scoping to one file or the
  last commit.
- Accepting every suggestion blindly — remind: read every change.

**Hints:**

- If stuck on A: "limit it to `git show HEAD` so it's one commit."
- If stuck on B: "run `npm test` (or your test command) first so the
  failure is real."
- If stuck on C: "use `git log --oneline -10` output as the input."

## If the official marketplace is unreachable

Fallback plugin: `team-dev-toolkit` from `./plugin-marketplace` (no network).
Tasks become: install it, run `/team-dev-toolkit:review` or `:release-notes`
on `repo/orders-demo`, then do task 3 in their own repo.
