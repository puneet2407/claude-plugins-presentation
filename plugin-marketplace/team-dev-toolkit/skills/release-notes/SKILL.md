---
name: release-notes
description: Write release notes from merged git history. Groups changes under Features, Fixes, and Chores with each line under 15 words. Use when asked for release notes, a changelog entry, or a summary of what shipped.
---

Write release notes for the requested range.

## Steps

1. Pick the range. Default to the last tag if one exists, otherwise the last
   10 merge commits or the last sprint's worth of history:

   ```bash
   git log --merges --oneline -15
   git log --oneline main --since="2 weeks ago"
   ```

   If the user names a range (`v1.2..v1.3`, a date, a PR list), use that.

2. Classify each merged change by its commit message prefix or content:

   - **Features** — `feat:`, new capabilities
   - **Fixes** — `fix:`, bug corrections
   - **Chores** — `chore:`, `docs:`, `refactor:`, dependency and tooling work

3. Write the notes:

   ```markdown
   ## Features
   - <one line, under 15 words>

   ## Fixes
   - <one line, under 15 words>

   ## Chores
   - <one line, under 15 words>
   ```

## Rules

- Every bullet under 15 words. Rewrite, don't truncate mid-thought.
- Group strictly: a change goes in exactly one section.
- Skip merge-commit boilerplate; describe what changed, not that it merged.
- If a section has nothing, write `None` under it rather than omitting it.
- No hype, no version numbers you can't verify from git.
