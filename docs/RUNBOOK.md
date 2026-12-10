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

If you're running the optional demo-plugins tour (1:15–1:25), install the
four plugins now from the kit root, not live from GitHub on venue Wi-Fi:

```bash
claude plugin marketplace add .
claude plugin install team-conventions@team-demo-plugins
claude plugin install safety-guardrails@team-demo-plugins
claude plugin install onboarding-buddy@team-demo-plugins
claude plugin install team-tickets@team-demo-plugins
```

These are safe to have installed during Demos 1–3: the guardrail hooks only
block force-pushes to main, `rm -rf /`, `curl | sh`, `git reset --hard origin`
and secret files, none of which the demos touch. You also need `python3`.

---

## 0:00–0:05 Opening

- Welcome, agenda (slides or `slides/index.html`).
- House rule for the lab: no secrets, no client data, read every change.

## 0:05–0:25 Presentation

- `slides/claude-plugins-session.pptx` (12 slides) or `slides/index.html`.
- Speaker notes on every slide carry the minute ranges.
- Interactive deck (27 slides, covers the full session including demos, tour,
  lab, Q&A, a team FAQ and a recovery slide):
  https://claude.ai/artifact/5vjULo8UcpwN1z8kMr8Bm5
  - Present it from the browser: click-to-reveal steps and the typing
    terminals only run there. PPTX/PDF exports flatten terminals to stills.
  - Terminal output on the review, debug, release, MCP and lab slides is
    illustrative, not recorded. Judge the live demos by structure.
  - The link is private to its owner until shared from claude.ai.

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

## 1:15–1:25 Demo plugins tour (optional, 10 min)

Purpose: `team-dev-toolkit` shows skills, an agent and a hook. This tour
shows **one plugin per component type**, including an MCP server, so
attendees see the full range. Source: `DEMO_PLUGINS.md`, marketplace
`team-demo-plugins` (`.claude-plugin/marketplace.json` at the kit root).

**Timing:** running it cuts Q&A to 5 minutes. If the lab ran long or the room
has plenty of questions, skip it and point people to `DEMO_PLUGINS.md`
instead. Short version (5 min): do only steps 3 (hooks) and 5 (MCP). They're
the two component types the main demo doesn't show live.

State: `cd repo/orders-demo && git checkout main && claude`. All four plugins
already installed (see "Before you start").

1. **Browse (1 min):** `/plugin` › Marketplaces › team-demo-plugins. Open
   `safety-guardrails` and point at "Will install". Talking point: you can
   see exactly what a plugin brings before you install it.
2. **Skills (2 min):** stage any small change, then ask
   `write a commit message for what I've staged`. Claude picks up the
   `commit-message` skill without being told. Then run
   `/team-conventions:standup`. It only runs when called because it sets
   `disable-model-invocation: true`.
3. **Hooks (2 min):** ask `show me what's in .env`. The `PreToolUse` hook
   blocks the read and tells Claude why (no `.env` file needs to exist).
   Then have Claude edit any file and show the audit log, `edits.log` in the
   plugin's data folder under `~/.claude/plugins/data/`. Talking point: hooks
   are code, not instructions, so Claude can't talk its way past them.
4. **Agent (3 min):** `/onboarding-buddy:tour`. The `codebase-guide` agent
   has only Read, Grep and Glob, so it can't change anything. Talking point:
   limit what an agent can do through its tool list, not its prompt.
5. **MCP (2 min):** `/mcp` shows `plugin:team-tickets:tickets` connected.
   Then `/team-tickets:pick-up-ticket DEV-103`. Claude fetches the ticket and
   plans the work. Use DEV-103 (README test docs) because it fits
   orders-demo. DEV-101 asks for a login endpoint this repo doesn't have.

Good result: each step shows its component working. Wording will vary; the
block in step 3 is the one that must work exactly.

Afterwards: `git checkout . && git checkout main` to drop the scratch change.

## 1:25–1:30 Best practices, Q&A, wrap-up (5 min; 1:15–1:30 if you skip the tour)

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
| `.env` read not blocked (tour step 3) | `/plugin` › Installed: is `safety-guardrails` enabled? Check `python3` is on PATH |
| `tickets` missing or failed in `/mcp` | Check `python3` is on PATH, then `/reload-plugins` |
| Demo-plugin commands not found | `claude plugin marketplace add .` from the kit root, then install (see "Before you start") |

After the session, remove the demo plugins with the uninstall commands in
`DEMO_PLUGINS.md` ("Reset after the demo").
