# team-demo-plugins

Four small Claude Code plugins for the session "Exploring Claude Plugins for Developer Productivity". Each one shows a different kind of component.

| Plugin | Shows | Try it |
| --- | --- | --- |
| `team-conventions` | Skills | `/team-conventions:standup`, or ask "write a PR description for this branch" and Claude picks up `pr-description` on its own |
| `safety-guardrails` | Hooks | Ask Claude to read `.env` or run `git push --force origin main`; the hook blocks it and tells Claude why |
| `onboarding-buddy` | Agent + skill | `/onboarding-buddy:tour` or `/onboarding-buddy:tour the payments module` |
| `team-tickets` | MCP server | `/team-tickets:pick-up-ticket`, or ask "what's on the team board?" |

Requirements: Claude Code and `python3` on your PATH (the hooks and the MCP server are plain Python, no packages).

## Install

From GitHub (this branch):

```bash
claude plugin marketplace add puneet2407/claude-plugins-presentation#demo-plugins
claude plugin install team-conventions@team-demo-plugins
claude plugin install safety-guardrails@team-demo-plugins
claude plugin install onboarding-buddy@team-demo-plugins
claude plugin install team-tickets@team-demo-plugins
```

Or inside a session: `/plugin marketplace add puneet2407/claude-plugins-presentation#demo-plugins`, then install from the Discover tab. From a local clone, use `./claude-plugins-presentation` instead.

To load just one plugin for one session without installing: `claude --plugin-dir ./plugins/safety-guardrails` from the repo root.

## Suggested demo order (about 10 minutes)

1. **Browse** (1 min): `/plugin` › Marketplaces › team-demo-plugins. Open `safety-guardrails` and point at "Will install".
2. **Skills** (2 min): ask "write a commit message for what I've staged". Claude uses `commit-message` without being told. Then run `/team-conventions:standup`, which only runs when called (`disable-model-invocation: true`).
3. **Hooks** (2 min): ask "show me what's in .env". The `PreToolUse` hook blocks the read. Then ask Claude to edit any file and show the audit log: `claude plugin details safety-guardrails` names the plugin; the log is `edits.log` in the plugin's data folder (`~/.claude/plugins/data/...`).
4. **Agent** (3 min): `/onboarding-buddy:tour` in a real repo. The `codebase-guide` agent has only Read, Grep and Glob, so it can't change anything.
5. **MCP** (2 min): `/mcp` shows `plugin:team-tickets:tickets` connected. Then `/team-tickets:pick-up-ticket DEV-101`: Claude fetches the ticket and plans the work.

## Reset after the demo

```bash
claude plugin uninstall team-conventions@team-demo-plugins
claude plugin uninstall safety-guardrails@team-demo-plugins
claude plugin uninstall onboarding-buddy@team-demo-plugins
claude plugin uninstall team-tickets@team-demo-plugins
claude plugin marketplace remove team-demo-plugins
```

These are teaching examples. The guardrail rules are deliberately short; a real team would extend them and review them like any other code.
