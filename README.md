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
- **Slides** — `slides/claude-plugins-session.pptx` (12 slides, speaker
  notes) and `slides/index.html` (interactive deck covering the whole
  session). `slides/COMMAND_CHEAT_SHEET.pdf` is the one-page handout;
  `docs/COMMAND_CHEAT_SHEET.pdf` is an attendee-pack copy.
- **Docs** — `docs/RUNBOOK.md` is the minute-by-minute plan;
  `docs/RECOVERY.md` covers failures; `docs/LAB_WORKSHEET.md` (+PDF) is the
  attendee lab.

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
2. Deck: `slides/index.html` or the pptx, 20 minutes.
3. Demo: three skills on `repo/orders-demo` (review → debug → release
   notes), ~30 minutes.
4. Lab: attendees install `commit-commands` and adapt a prompt, ~20 minutes.
5. Q&A from `docs/QA.md`, feedback from `docs/FEEDBACK_FORM.md`.

## Rebuild everything

- Demo repo: `FORCE=1 scripts/build-repo.sh`
- Slides: `python3 slides/build-slides.py` (auto-creates a venv if needed)
- PDFs: regenerate from the print HTML with `wkhtmltopdf`
  (`docs/lab-worksheet-print.html`, `slides/cheat-sheet.html`)

## Verified facts

All plugin commands and file formats were checked against the official docs
on 2026-11-28 — see `docs/SOURCES.md` for every claim with its source URL.
