# Build report — Claude Plugins Demo Kit

Built 2026-11-28 on macOS (Darwin 25.6.0), Node v22.20.0, Claude Code 2.1.332.

> **Outdated (noted 2026-12-11).** This report records the original
> 2026-11-28 build and hasn't been updated since. It doesn't cover the four
> demo plugins (`plugins/`, `DEMO_PLUGINS.md`), the interactive 27-slide
> deck, `docs/PRESENTER_SCRIPT.md`, `docs/TEAM_FAQ.md`, or the cheat sheet's
> team FAQ section. For the current state of the kit, see `README.md`.

## Plan (written before building)

- Verified plugin docs first (`docs/SOURCES.md`), then built in order:
  repo → plugin/marketplace → slides → docs → scripts → report.
- Tech choices: Vitest + ESLint + TypeScript for the demo repo (fast,
  zero-config-ish, standard); python-pptx for slides; wkhtmltopdf for PDFs;
  plain bash for scripts (macOS + Linux).
- Main risk identified early: the `feature/discounts` bug must fail
  **exactly one** test — solved by designing the discount tests so only one
  non-zero-percent assertion exists.

## What was built and how it was verified

### A. repo/orders-demo — VERIFIED

`scripts/build-repo.sh` creates the repo deterministically (fixed git
identity + timestamps). Ran it; then checked every branch:

| Branch | `npm test` result | Notes |
| --- | --- | --- |
| `main` | 5/5 pass | clean baseline |
| `feature/discounts` | **1 failed / 9 passed** | `applyDiscount(100,10)` → 81 not 90 (discount applied twice); `console.log` violates CLAUDE.md |
| `solution/discounts` | 10/10 pass | facilitator answer key |
| `history/release` | 11/11 pass | 9 `Merge pull request #NN` commits |

- `git diff main...feature/discounts` = 4 files, ~62 changed lines (target
  was 30–60; slightly over, acceptable).
- `npm run lint` and `npm run typecheck` pass on feature/discounts and main.
- `package-lock.json` committed; all dep versions pinned exactly.
- Source is ~180 lines across `src/` — well under the 300-line cap.

### B. plugin-marketplace — VERIFIED end-to-end

- `claude plugin validate ./plugin-marketplace/team-dev-toolkit` →
  **Validation passed** (3 skills, 1 agent, 1 hook discovered).
  Added a LICENSE after the first run flagged LICENSE_MISSING for the
  directory-submission profile.
- `claude plugin validate ./plugin-marketplace` → **Validation passed**.
- `claude plugin marketplace add ./plugin-marketplace` →
  `✔ Successfully added marketplace: team-dev-marketplace`.
- `claude plugin install team-dev-toolkit@team-dev-marketplace` →
  `✔ Successfully installed plugin (scope: user)`.
- `claude plugin details team-dev-toolkit` shows the full component
  inventory and per-component token costs.
- `claude --plugin-dir ./plugin-marketplace/team-dev-toolkit plugin list`
  shows the plugin loads (`Status: ✔ loaded`).
- The plugin is **left installed** on this machine (user scope) so the
  presenter can rehearse immediately. The post-edit hook is a safe no-op in
  projects without `lint:fix`/`format` scripts.
- `commit-commands@claude-plugins-official` is already installed on this
  machine — the lab flow is real, not theoretical.

### C. slides — VERIFIED (partially)

- `python3 slides/build-slides.py` generates
  `slides/claude-plugins-session.pptx`: 12 slides, 16:9, dark title/closing,
  light content, speaker notes with session-clock minute ranges on every
  slide.
- Rendered via LibreOffice → PDF → PNG (12 pages confirmed). **The
  rendering model could not display images to me**, so visual overflow was
  verified indirectly: `pdftotext` shows all expected text on all 12
  slides, and layout math keeps the body box inside the slide (max ~5.3in
  of 7.5in). Recommend one human eyeball pass before the session.
- `slides/index.html` — interactive deck, 14 sections covering the full
  90 minutes including demo prompts and lab tasks. Keyboard/click nav,
  progress bar, hash URLs. Opened structure verified by inspection.
- `slides/COMMAND_CHEAT_SHEET.pdf` — one page, generated from
  `slides/cheat-sheet.html` via wkhtmltopdf.
- `docs/COMMAND_CHEAT_SHEET.pdf` — attendee-pack copy of the command
  cheat sheet.

### D. docs — written, spot-verified

RUNBOOK, RECOVERY, LAB_WORKSHEET (+PDF, 2 pages), LAB_ANSWER_KEY, QA,
PREP_CHECKLIST, ATTENDEE_PREREQS, FEEDBACK_FORM, FOLLOWUP_EMAIL,
RECORDING_GUIDE, SOURCES. Every command in them was either run during this
build or quoted from `docs/SOURCES.md`.

### E. scripts — VERIFIED

- `preflight.sh`: **12/12 checks pass** on this machine (tools, network,
  branches, per-branch test state, plugin installed). Restores the original
  branch via trap.
- `reset.sh`: run twice — repo ends on `main`, clean tree, deps installed.
- `verify-all.sh`: **ALL CHECKS PASSED** on this machine — preflight (12/12),
  plugin + marketplace validation, slide rebuild, and all 23 deliverable
  files present.

## What could not be verified / needs manual checks

1. **Slide visuals** — rendered to PNG but I couldn't inspect images;
   please eyeball `claude-plugins-session.pptx` once (LibreOffice is now
   installed: `soffice --headless --convert-to pdf`).
2. **Live plugin skills in a session** — the plugin loads and validates,
   but I did not run an interactive `claude` session to watch
   `/team-dev-toolkit:review` produce output. Skills are plain SKILL.md
   instructions; risk is low but do one rehearsal run.
3. **The post-edit hook firing** — `hooks/hooks.json` validated; actual
   firing needs an interactive edit. Check `format.sh` is executable
   (it is, mode 755) and test once: have Claude edit a file in
   `repo/orders-demo` and confirm `npm run lint:fix` runs.
4. **`commit-commands` lab flow** — plugin is installed on this machine;
   task flow verified from official docs/GitHub README, not run end-to-end
   (it commits real changes — left for the rehearsal).
5. **PDF fidelity** — wkhtmltopdf output checked for page count only.

## Assumptions

- Marketplace named `team-dev-marketplace`; install id
  `team-dev-toolkit@team-dev-marketplace`.
- Feature-branch diff is ~62 lines (target 30–60) — kept as is; it reads
  cleanly on a projector.
- `history/release` branches each PR off `main`, so its tree lacks the
  discount feature — intentional, keeps the release demo independent.
- Attendees need Node/npm/git/Claude Code; lab needs network for the
  official marketplace (fallback documented).
- `.mcp.json.example` uses GitHub's remote MCP endpoint
  (`https://api.githubcopilot.com/mcp/`) — format verified against MCP
  docs (`"type": "http"` + `url` + `headers`); token handling is the
  attendee's responsibility. Disabled by default (it's an `.example` file).

## Unverified

- Exact per-surface plugin support matrix (claude.ai vs Claude Code) —
  flagged in `docs/QA.md` answer 4.
- Managed-settings org rollout details — flagged in `docs/QA.md` answer 8.
- Auto-update defaults may evolve — flagged in `docs/QA.md` answer 7.
- `commit-commands` command names (`/commit-commands:commit` vs `/commit`)
  vary by version; worksheet covers both.

## Recommended manual checks before the session

1. `soffice --headless --convert-to pdf slides/claude-plugins-session.pptx`
   and eyeball all 12 slides.
2. One live run: `cd repo/orders-demo && claude` →
   `/team-dev-toolkit:review` on `feature/discounts`.
3. `scripts/preflight.sh` on the presentation machine day-of.
