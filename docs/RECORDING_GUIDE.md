# Recording guide — backup videos for each demo

Record each demo once, ahead of the session. Each video should be **2–3
minutes** — long enough to carry the demo if live fails, short enough to
edit quickly. Store them somewhere the presenter can reach offline
(local disk + cloud drive).

## General setup

- Record the **full terminal** (iTerm2/Terminal at readable font size,
  dark background, ~14–16pt) — viewers need to read commands and output.
- Use macOS Screenshot toolbar (`Cmd+Shift+5`) → "Record Entire Screen",
  or OBS if you want facecam in the corner (optional).
- Announce what you're doing as you go — these are backups *and* async
  content for people who couldn't attend.
- Before recording: `./scripts/preflight.sh`, `cd repo/orders-demo`,
  confirm the plugin is installed (`claude plugin list`).

## Shot list — Demo 1: code review (~2.5 min)

State: `feature/discounts` checked out, fresh `claude` session in
`repo/orders-demo`.

1. (0:00) `git checkout feature/discounts && git log --oneline -3` — show
   where we are.
2. (0:15) Type `/team-dev-toolkit:review` — let Claude work; don't cut
   (thinking time is part of the story).
3. (0:45–2:00) Narrate the output as it streams: "bugs first — it found the
   double discount in src/discount.ts… now style — console.log violates
   CLAUDE.md… each finding has file, line, and a suggested fix."
4. (2:00–2:30) Scroll back to CLAUDE.md briefly: "these rules came from the
   repo, not from me repeating myself."

## Shot list — Demo 2: debug (~3 min)

Same branch, same or new session.

1. (0:00) `npm test` — let the failure print: expected 90, received 81.
2. (0:20) `/team-dev-toolkit:debug` — narrate: it reproduces, traces to
   `applyDiscount`, explains in two sentences.
3. (1:30–2:30) **Hold on the proposed fix.** Say: "before I accept, I read
   it — smallest change, doesn't touch the test." This is the key beat.
4. (2:30–3:00) Accept, `npm test` green. Optionally
   `git diff feature/discounts solution/discounts` to show the "answer key".

## Shot list — Demo 3: release notes (~2 min)

1. (0:00) `git checkout history/release && git log --oneline -12` — nine
   PR-style merges.
2. (0:15) `/team-dev-toolkit:release-notes`.
3. (0:45–1:45) Narrate the grouped output: features (CSV export, money
   formatting, status labels), fixes (createdAt date), chores
   (editorconfig, license, README).
4. (1:45–2:00) "Same skill, different state — it works from git history,
   not hardcoded answers."

## Naming and storage

```
recordings/
  demo1-review.mp4
  demo2-debug.mp4
  demo3-release-notes.mp4
```

Keep them under 3 minutes each, 1080p, and verify they play with sound
off (narration is in the voiceover; on-screen text carries the rest).
