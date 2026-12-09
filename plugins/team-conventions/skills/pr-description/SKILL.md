---
name: pr-description
description: Write a pull request description in the team's format. Use when the user asks for a PR description, a PR summary, or is about to open a pull request.
---

Write a pull request description for the current branch.

1. Run `git log --oneline origin/HEAD..HEAD` (fall back to `main..HEAD`) and `git diff --stat` against the same base to see what changed.
2. Write the description in exactly this format:

```
## What changed
- 2 to 4 bullets, each one user-visible or reviewer-relevant change

## Why
One or two sentences on the problem this solves.

## How it was tested
- The tests added or run, and any manual checks

## Risks and rollback
- What could break, and how to roll back
```

Rules:
- Keep it under 200 words.
- If the branch name contains a ticket id such as `ABC-123`, add `Ticket: ABC-123` as the first line.
- Do not invent tests that were not run. If you can't tell, write "Not tested yet" under How it was tested.
