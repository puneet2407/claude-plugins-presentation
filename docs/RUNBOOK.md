# Runbook — 90-minute session

Session: "Exploring Claude Plugins for Developer Productivity"
Kit root: the folder containing this file's parent (`claude-plugins-demo-kit/`).

**Golden rule:** AI output varies between runs. Judge demos by structure —
bugs listed before style, a two-sentence root cause, grouped release notes —
not by exact wording.

Times below are session-clock minutes.

## Before you start (T-15 min)

```bash
cd claude-plugins-demo-kit
./scripts/preflight.sh
```

All checks should pass. Preflight verifies Node/npm, git, the Claude Code CLI,
reachability of the docs site, the four repo branches, and the expected test
state on each branch.

Plugin should already be installed (it persists in `~/.claude`):

```bash
claude plugin list | grep team-dev-toolkit
```

If missing:

```bash
claude plugin marketplace add ./plugin-marketplace
claude plugin install team-dev-toolkit@team-dev-marketplace
```

---

## 0:00–0:05 Opening

- Welcome, agenda (slides or `slides/index.html`).
- House rule for the lab: no secrets, no client data, read every change.

## 0:05–0:25 Presentation

- `slides/claude-plugins-session.pptx` (12 slides) or `slides/index.html`.
- Speaker notes on every slide carry the minute ranges.

## 0:25–0:55 Live demo (30 min)

Setup: `cd repo/orders-demo && claude` — start a Claude Code session in the
repo. The plugin is already installed; skills appear as
`/team-dev-toolkit:*`.

### Demo 1 — Code review (0:25–0:33, ~8 min)

State: `git checkout feature/discounts` (already checked out after build).

1. `git checkout feature/discounts`
2. In Claude Code: `/team-dev-toolkit:review`
3. Good result: findings grouped **bugs first, style second**. Expect at
   minimum:
   - `src/discount.ts` — discount applied twice (`discountedOnce` then
     `discountedTwice`) → `applyDiscount(100, 10)` returns 81, not 90.
   - `src/discount.ts` — `console.log` violates the CLAUDE.md hard rule.
   - Each finding has file, line, and a suggested fix. Verdict at the end.
4. Talking points: the skill read `CLAUDE.md` and `git diff main...HEAD` on
   its own; it delegated the detailed read to the `reviewer` agent; output is
   structured for a human to act on.

If the review misses the bug: prompt `check src/discount.ts line by line —
the discount is applied to an already-discounted value`. Recover via
RECOVERY.md.

### Demo 2 — Debug (0:33–0:45, ~12 min)

State: still on `feature/discounts`.

1. `npm test` — show the one failing test:
   `applyDiscount › applies a 10% discount to a 100 total` (expected 90,
   received 81).
2. In Claude Code: `/team-dev-toolkit:debug`
3. Good result:
   - Reproduces/runs the test itself.
   - **Root cause in two sentences**: discount applied twice.
   - Points at `src/discount.ts` `applyDiscount`.
   - Proposes the smallest fix and **does not modify the test**.
4. Key moment: **read the proposed change before accepting it.** Say out loud:
   "the skill told me what it would do; I decide."
5. Optionally accept the fix, re-run `npm test` → green. Then
   `git checkout .` or move on — do NOT commit; `solution/discounts` exists
   for comparison: `git diff feature/discounts solution/discounts`.

### Demo 3 — Release notes (0:45–0:52, ~7 min)

State: `git checkout history/release`.

1. `git log --oneline -12` — show the nine `Merge pull request #NN` commits.
2. In Claude Code: `/team-dev-toolkit:release-notes`
3. Good result: notes grouped under **Features / Fixes / Chores**, each line
   under ~15 words, describing what changed (CSV export, money formatting,
   status labels = features; createdAt date fix = fix; editorconfig, license,
   README = chores).
4. Talking points: same skill, different repo state — plugins are reusable
   because they work from git history and conventions, not hardcoded answers.

### After the demos (0:52–0:55)

- `git checkout main` to leave the repo clean.
- One-line bridge to the lab.

## 0:55–1:15 Hands-on lab (20 min)

Attendees follow `docs/LAB_WORKSHEET.md` (print or share). Tasks:

1. (~5 min) Install `commit-commands@claude-plugins-official` via
   `/plugin install commit-commands@claude-plugins-official`.
2. (~5 min) Use `/commit-commands:commit` (or `/commit`) on a scratch change.
3. (~10 min) Adapt a prompt to their own code.

Facilitator: circulate, use `docs/LAB_ANSWER_KEY.md` for hints. Official
marketplace needs network — if it's down, attendees can still install
`team-dev-toolkit` from `./plugin-marketplace` and try the three skills.

## 1:15–1:30 Best practices, Q&A, wrap-up (15 min)

- Best-practices slide (deck slide 11 / pptx slide 11).
- Q&A — `docs/QA.md` has ten likely questions with honest answers.
- Feedback: `docs/FEEDBACK_FORM.md`.
- Close: point to the kit README, cheat sheet (`slides/COMMAND_CHEAT_SHEET.pdf`),
  and follow-up email (`docs/FOLLOWUP_EMAIL.md`).

---

## Recovery quick reference

Full table in `docs/RECOVERY.md`. Most likely issues:

| Symptom | First move |
| --- | --- |
| `/team-dev-toolkit:review` not found | `/reload-plugins`, then check `/plugin` Installed tab |
| Plugin not installed | `claude plugin install team-dev-toolkit@team-dev-marketplace` |
| Test doesn't fail on feature/discounts | `git status` — must be clean on that branch; `scripts/reset.sh` |
| Claude gives wrong-structured output | Re-prompt narrowly; fall back to recorded video |
