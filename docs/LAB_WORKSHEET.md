# Lab worksheet — hands-on with a real plugin

**Time:** ~20 minutes (0:55–1:15) · **Goal:** install and use a plugin from
Anthropic's official marketplace.

## Rules

- No secrets, tokens, or keys anywhere — use placeholders only.
- No client or customer data. Sample/fake data only.
- Read every change a plugin or Claude suggests before accepting it.
- It's fine to be slow; finishing task 3 partially still counts.

## Setup (2 min)

1. Open a terminal in any small project or an empty folder.
2. Start Claude Code: `claude`
3. Make sure you're signed in (the prompt shows your account).

## Task 1 — Install a plugin (~5 min)

Install the official `commit-commands` plugin:

```text
/plugin install commit-commands@claude-plugins-official
```

Pick a scope (user is fine). When it finishes, confirm it loaded:

- Type `/` and look for `commit-commands` skills, or
- Run `/plugin` → **Installed** tab, or
- In your shell: `claude plugin list`

**Done when:** you can see `commit-commands@claude-plugins-official` listed
as enabled, and `/commit-commands:commit` (or `/commit`) is available.

> No network? Install the local demo plugin instead:
> `/plugin marketplace add <path-to-kit>/plugin-marketplace` then
> `/plugin install team-dev-toolkit@team-dev-marketplace`, and use
> `/team-dev-toolkit:review` as your task-3 practice instead.

## Task 2 — Use it (~5 min)

1. In your project, make any small change — edit a file, fix a typo, add a
   comment.
2. In Claude Code, run:

   ```text
   /commit-commands:commit
   ```

   (On older versions the command may be `/commit`.)
3. Watch what it does: it reviews your changes, drafts a commit message in
   your repo's style, stages files, and commits.
4. In your shell, check the result: `git log -1 --stat`

**Done when:** `git log -1` shows a commit Claude drafted, and you can
explain what it staged and why.

## Task 3 — Adapt a prompt to your own code (~10 min)

Pick ONE and try it in a repo you actually work in (or a scratch copy):

- **A. Review prompt.** Ask Claude: "Review the last commit against this
  repo's conventions. List bugs first, then style issues, with file and
  line." Compare its findings to your own review of the same diff.
- **B. Debug prompt.** Find (or introduce) a small bug, run the tests, and
  ask: "This test is failing. Find the root cause, explain it in two
  sentences, and propose the smallest fix. Do not change the test."
- **C. Release notes.** Ask: "Summarize the last 10 merged changes grouped
  under Features, Fixes, and Chores, each line under 15 words."

**Done when:** you have one piece of output from your own code that you'd
actually show a teammate — and you can say what the plugin (or prompt)
did that a plain chat wouldn't.

## Reflection (2 min)

- What did the plugin do that a plain prompt wouldn't have?
- What would you need to add before trusting it on real client code?
- Which of your team's repeated tasks could become a skill?

## Resources

- Plugin docs: https://code.claude.com/docs/en/plugins
- This kit: `README.md`, `docs/RUNBOOK.md`, `slides/COMMAND_CHEAT_SHEET.pdf`
- Answers for facilitators: `docs/LAB_ANSWER_KEY.md`
