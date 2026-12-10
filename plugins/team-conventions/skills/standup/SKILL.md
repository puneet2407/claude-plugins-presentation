---
name: standup
description: Draft a short standup update from the user's recent git activity
disable-model-invocation: true
---

Draft my standup update.

1. Run `git log --since="1 day ago" --author="$(git config user.email)" --oneline --all` to find what I did. On Mondays use `--since="3 days ago"`.
2. Run `git status --short` to see work in progress.
3. Write three short sections, at most 3 bullets each:
   - **Yesterday**: what was finished, in plain words (not commit hashes)
   - **Today**: the likely next step, based on work in progress
   - **Blockers**: "None" unless the commits or branch names suggest one
