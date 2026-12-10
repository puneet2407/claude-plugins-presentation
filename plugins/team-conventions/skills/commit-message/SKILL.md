---
name: commit-message
description: Write a commit message in Conventional Commits format for the staged changes. Use when the user asks for a commit message or asks Claude to commit.
---

Write a commit message for the staged changes (`git diff --cached`).

Format:

```
<type>(<scope>): <summary in imperative mood, max 72 characters>

<body: what and why, wrapped at 72 characters, optional for small changes>
```

- `type` is one of: feat, fix, docs, refactor, test, chore, perf, ci.
- `scope` is the main folder or module touched; leave it out if the change spans many.
- If nothing is staged, say so and suggest which files to stage. Do not stage files yourself unless asked.
