# Claude Plugins Demo Kit

Everything needed to run a 90-minute peer session, **"Exploring Claude
Plugins for Developer Productivity"**: a 5-minute opening, 20-minute
presentation, 30-minute live demo, 20-minute hands-on lab, and Q&A.

Built for attendees who may have used AI assistants but have never installed
a Claude Code plugin. Everything runs locally — the only network need is the
lab's official plugin install.

## Folder layout

```
claude-plugins-demo-kit/
  README.md                     this file
  BUILD_REPORT.md               what was built, verified, and open issues
  DEMO_PLUGINS.md               the four demo plugins: install, try, uninstall
  .claude-plugin/               team-demo-plugins marketplace (repo root)
  plugins/                      the four demo plugins, one per component
  repo/orders-demo/             sample project (own git history + branches)
  plugin-marketplace/           local marketplace + team-dev-toolkit plugin
  slides/                       pptx deck, generator, HTML deck, cheat sheet
  docs/                         runbook, worksheets, Q&A, checklists, guides
  scripts/                      build-repo, preflight, reset, verify-all
```

## The pieces

- **`repo/orders-demo`** — tiny TypeScript + React orders service (<300
  lines). Branches: `main` (clean), `feature/discounts` (planted bug +
  style violation, one failing test), `solution/discounts` (facilitator
  answer key), `history/release` (9 PR-style merges for release notes).
- **`plugin-marketplace/team-dev-toolkit`** — a real plugin with three
  skills (`review`, `debug`, `release-notes`), a `reviewer` subagent, and a
  safe post-edit formatting hook. Installs with no network access.
- **Demo plugins** (`plugins/`, listed in the repo-root marketplace
  `team-demo-plugins`) — four small plugins, one per component type:
  `team-conventions` (skills), `safety-guardrails` (hooks),
  `onboarding-buddy` (agent + skill) and `team-tickets` (a local Python MCP
  server). Used in the optional tour; see `DEMO_PLUGINS.md`.
- **Slides** — the main deck is an interactive 27-slide deck covering the
  whole session, with click-to-reveal steps, animated terminals and speaker
  notes: https://claude.ai/artifact/5vjULo8UcpwN1z8kMr8Bm5 (private to its
  owner until shared). Present it from the browser. The older
  `slides/claude-plugins-session.pptx` (12 slides) and `slides/index.html`
  still work as backups. `slides/COMMAND_CHEAT_SHEET.pdf` is the one-page
  handout, with commands and a team FAQ; `docs/COMMAND_CHEAT_SHEET.pdf` is an
  identical copy for the attendee pack.
- **Docs** — `docs/RUNBOOK.md` is the minute-by-minute plan;
  `docs/PRESENTER_SCRIPT.md` is a word-for-word script for every slide;
  `docs/RECOVERY.md` covers failures; `docs/LAB_WORKSHEET.md` (+PDF) is the
  attendee lab; `docs/QA.md` and `docs/TEAM_FAQ.md` prepare you for
  questions.

## Rehearse in 15 minutes

```bash
./scripts/build-repo.sh      # build repo/orders-demo from scratch (once)
./scripts/preflight.sh       # verify machine + repo state
claude plugin marketplace add ./plugin-marketplace
claude plugin install team-dev-toolkit@team-dev-marketplace
cd repo/orders-demo
claude                       # then: /team-dev-toolkit:review on feature/discounts
```

`./scripts/reset.sh` restores the repo between rehearsals.
`./scripts/verify-all.sh` runs the full check suite.

## Run the session

Follow `docs/RUNBOOK.md` top to bottom. The short version:

1. `scripts/preflight.sh` — all green.
2. Deck: the interactive deck (or the pptx as a backup), 20 minutes.
   `docs/PRESENTER_SCRIPT.md` has what to say on each slide.
3. Demo: three skills on `repo/orders-demo` (review → debug → release
   notes), ~30 minutes.
4. Lab: attendees install `commit-commands` and adapt a prompt, ~20 minutes.
5. Optional tour of the four demo plugins, ~10 minutes (install them
   beforehand; see `DEMO_PLUGINS.md`). Skip it if the room has questions.
6. Q&A from `docs/QA.md` (and `docs/TEAM_FAQ.md` for adoption questions),
   feedback from `docs/FEEDBACK_FORM.md`.

## Rebuild everything

- Demo repo: `FORCE=1 scripts/build-repo.sh`
- Slides: `python3 slides/build-slides.py` (auto-creates a venv if needed)
- PDFs: regenerate from the print HTML with `wkhtmltopdf`
  (`docs/lab-worksheet-print.html`, `slides/cheat-sheet.html`)

## Verified facts

All plugin commands and file formats were checked against the official docs
on 2026-11-28 — see `docs/SOURCES.md` for every claim with its source URL.
The team FAQ (`docs/TEAM_FAQ.md`) was checked on 2026-12-10, with a source
URL on each answer.
