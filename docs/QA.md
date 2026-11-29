# Q&A — likely questions with honest answers

Ten questions peers actually ask. Answers marked **[unverified]** should be
re-checked against current docs before the session.

**1. How is this different from just using the chat window or Copilot?**
Plugins package more than prompts: skills, subagents, hooks that run
automatically on file edits, and MCP servers that connect tools. A plugin is
installed once and works the same for everyone on the team. Chat assistants
answer; plugins change what the tool does in your repo.

**2. Can I build my own plugin? Do I need to publish it?**
Yes — a plugin is just a folder with `.claude-plugin/plugin.json` plus
`skills/`, `agents/`, `hooks/`, or `.mcp.json`. You can test it with
`claude --plugin-dir ./my-plugin` without any marketplace, and share the
folder or a zip directly. Publishing to Anthropic's directory is optional and
requires review.

**3. Is it safe? What can a plugin actually do?**
A plugin can run code on your machine with your user privileges: hooks are
shell commands, MCP/LSP servers are processes, and `bin/` is added to the
shell PATH. Skills and agents are instructions that steer Claude. Review
`hooks/hooks.json`, `.mcp.json`, and `bin/` before installing, check the
marketplace source, and prefer official or team marketplaces. (Verified:
https://code.claude.com/docs/en/plugins/security.md)

**4. Does this work outside the terminal — claude.ai, VS Code, the desktop app?**
Plugins installed in Claude Code load in terminal, VS Code, JetBrains, and
desktop sessions on your machine. Plugins synced from your claude.ai account
also reach cloud sessions; cloud sessions don't see plugins installed only on
your laptop. Component support differs per surface — check the docs'
component support table. **[The exact per-surface matrix changes; verify at
https://claude.com/docs/plugins/platform-support if asked for detail.]**

**5. Will this replace jobs / make reviewers obsolete?**
It changes what reviewers spend time on: the plugin does the first pass —
conventions, obvious bugs, formatting — so humans review judgment calls.
Today's demos all end with a human deciding what to accept. The skill
proposes; you dispose.

**6. What does it cost?**
Plugin content itself is local files — no per-plugin fee. Skills and agents
add tokens to context when loaded (names/descriptions always, full text on
invoke); `claude plugin details <name>` shows the estimate. MCP servers add
their tool definitions. There's no marketplace fee for your own local or git
marketplace.

**7. How do updates work?**
Marketplaces can auto-update (on by default for Anthropic's official ones,
off for third-party/local). `claude plugin update <name>@<marketplace>`
updates one now; `/plugin` → Marketplaces → "Update marketplace" refreshes a
whole catalog. **[Auto-update defaults verified in install docs; behavior may
evolve — check https://code.claude.com/docs/en/plugins/install.md]**

**8. Can plugins be required across my whole team/org?**
Yes — project-scope installs write to `.claude/settings.json` (committed),
and organizations can pre-install or require plugins through managed
settings. See the org plugins docs. **[Managed-settings details:
https://code.claude.com/docs/en/plugins/org.md — skim before session]**

**9. What's the difference between a skill, an agent, and a hook?**
A skill is instructions Claude loads when relevant (also runnable as
`/plugin:skill`). An agent/subagent is a separate assistant with its own
context that Claude delegates to. A hook is a command that fires
automatically at lifecycle events like PostToolUse — no invocation needed.
MCP servers add external tools. A plugin packages any mix.

**10. Where do I go next?**
- Docs: https://code.claude.com/docs/en/plugins (start at "Create a plugin")
- `claude plugin init <name>` scaffolds a starter plugin
- Anthropic's `plugin-dev` plugin walks you through building one
- This kit's `plugin-marketplace/team-dev-toolkit` is a working example to
  copy and modify.
