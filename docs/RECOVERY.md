# Recovery — likely failures and fallbacks

For each failure: the fix, then the fallback if the fix doesn't work in time.
Demo clock references are from `RUNBOOK.md`.

| # | Failure | Likely cause | Fix | Fallback |
|---|---------|--------------|-----|----------|
| 1 | `/team-dev-toolkit:review` (or other skill) not found | Plugin not loaded in this session | Run `/reload-plugins`; check `/plugin` → Installed tab | `claude plugin install team-dev-toolkit@team-dev-marketplace`, then `/reload-plugins`. Last resort: `claude --plugin-dir ./plugin-marketplace/team-dev-toolkit` in a fresh session |
| 2 | `Plugin "team-dev-toolkit" not found in marketplace` | Marketplace not added on this machine | `claude plugin marketplace add ./plugin-marketplace` | Same — local path always works offline |
| 3 | `claude plugin marketplace add` says already added | Re-run after a previous install | Nothing — it's already there; run the install step | `claude plugin marketplace list` to confirm |
| 4 | Network down during lab | Official marketplace unreachable | Lab task 1 can't fetch `commit-commands` | Have attendees install `team-dev-toolkit@team-dev-marketplace` instead and run the three skills — same learning outcome |
| 5 | No output / Claude stalls | Session or model hiccup | `/reload-plugins`; re-send the prompt | Switch to the recorded backup video for that demo (`docs/RECORDING_GUIDE.md`) |
| 6 | Review output misses the planted bug | Model variance | Prompt: "re-check src/discount.ts — is the discount applied to an already-discounted value?" | Show `git diff main...feature/discounts` yourself and narrate; the lesson is the workflow, not the model |
| 7 | Debug skill edits the test file | Model decided the test was wrong | Interrupt, ask "why did you change the test?" — it's a teaching moment | Re-run with explicit prompt: "the test is correct; find the code bug" |
| 8 | `npm test` passes on feature/discounts | Wrong branch or stale node_modules | `git status`; `git checkout feature/discounts`; `npm install` if needed | `./scripts/reset.sh` rebuilds branch state |
| 9 | `npm test` errors (vitest missing) | `npm install` never ran after rebuild | `cd repo/orders-demo && npm install` | `scripts/preflight.sh` catches this — run it at T-15 |
| 10 | CLI not signed in | `claude` prints login prompt | `claude` → follow `/login` | Can't demo live; use recordings + walk the plugin files |
| 11 | Release notes look thin | Checked out wrong branch | `git checkout history/release`; `git log --oneline -12` should show 9 merges | `git log --merges main..history/release` |
| 12 | Hook doesn't run during demo | Plugin installed but session predates install | `/reload-plugins` or start a new session | Demo the hook by pointing at `hooks/hooks.json` and `scripts/format.sh` — explain, don't run |
| 13 | Marketplace install prompts for scope | Normal behavior | Pick **local** or **project** scope for the demo repo | Any scope works for the demo |
| 14 | Slides won't open | Wrong app/file | `slides/index.html` in any browser; pptx needs PowerPoint/Keynote/LibreOffice | Cheat sheet PDF has every command |

## Nuclear option

If the live environment is unusable: present slides 10–14 of the HTML deck,
show `plugin-marketplace/team-dev-toolkit/` in a file browser, and play the
backup recordings. The kit's structure itself demonstrates the concept.
