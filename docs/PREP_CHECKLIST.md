# Prep checklist

## One week before

- [ ] Read `README.md` and `docs/RUNBOOK.md` end to end once.
- [ ] Run `./scripts/build-repo.sh` on the presentation machine, then
      `./scripts/preflight.sh` — fix anything it flags.
- [ ] Install the plugin once:
      `claude plugin marketplace add ./plugin-marketplace` and
      `claude plugin install team-dev-toolkit@team-dev-marketplace`.
- [ ] Do a full timed rehearsal (90 min, or at least the 30-min demo block).
      Record it — the recording doubles as backup material.
- [ ] Skim `docs/QA.md`; rehearse answers to questions 1, 3, and 5.
- [ ] Confirm `claude` is signed in on the presentation machine
      (`claude` → check the account in the prompt).
- [ ] Download/print `slides/COMMAND_CHEAT_SHEET.pdf` for attendees.
- [ ] Send `docs/ATTENDEE_PREREQS.md` to attendees.

## Day before

- [ ] `./scripts/reset.sh` then `./scripts/preflight.sh` again.
- [ ] Rehearse demo 1 at minimum — review output quality varies most.
- [ ] Charge the machine; close unnecessary apps; test projector resolution
      (deck is 16:9).
- [ ] Test the venue network: can it reach code.claude.com and github.com?
      Lab task 1 needs it; demos 1–3 don't.
- [ ] Decide scope choice for plugin install during the demo (recommend
      "local" or "project").
- [ ] Prepare the lab: share `docs/LAB_WORKSHEET.md` link or print copies.

## One hour before

- [ ] `./scripts/preflight.sh` — all green or you know the workaround.
- [ ] `cd repo/orders-demo && git status` — clean tree on `main` or
      `feature/discounts` as the runbook says.
- [ ] `claude plugin list | grep team-dev-toolkit` — enabled.
- [ ] Open `slides/index.html` in a browser as backup to the pptx.
- [ ] Water, notes, and `docs/RECOVERY.md` open in a second window.
- [ ] Phone hotspot ready as network backup for the lab.
