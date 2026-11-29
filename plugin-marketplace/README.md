# plugin-marketplace

A local Claude Code plugin marketplace for the demo. No network access needed —
everything installs from this directory.

## Layout

```
plugin-marketplace/
  .claude-plugin/marketplace.json   catalog; lists team-dev-toolkit
  team-dev-toolkit/                 the plugin
    .claude-plugin/plugin.json      manifest (name is required)
    skills/{review,debug,release-notes}/SKILL.md
    agents/reviewer.md              reviewer subagent
    hooks/hooks.json                PostToolUse formatter hook
    scripts/format.sh               the hook's command
    .mcp.json.example               optional GitHub MCP (disabled)
```

## Install

From the kit root:

```bash
claude plugin marketplace add ./plugin-marketplace
claude plugin install team-dev-toolkit@team-dev-marketplace
```

Inside a Claude Code session:

```text
/plugin marketplace add ./plugin-marketplace
/plugin install team-dev-toolkit@team-dev-marketplace
```

For a one-off test without installing:

```bash
claude --plugin-dir ./plugin-marketplace/team-dev-toolkit
```

## Use the skills

Skills are namespaced `<plugin>:<skill>`:

```text
/team-dev-toolkit:review
/team-dev-toolkit:debug
/team-dev-toolkit:release-notes
```

The reviewer subagent loads as `team-dev-toolkit:reviewer` and can be invoked
explicitly with `@agent-team-dev-toolkit:reviewer`.

## Validate

```bash
claude plugin validate ./plugin-marketplace/team-dev-toolkit
claude plugin validate ./plugin-marketplace
```

Both should print `Validation passed`.
