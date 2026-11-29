# Sources — verified facts used in this kit

Every command, file format, and claim in this kit was checked against the official
Claude Code documentation on 2026-11-28. If a fact here disagrees with the docs,
the docs win.

Base docs index: https://code.claude.com/docs/llms.txt

## What a plugin is

- A plugin is a directory of components (skills, agents, hooks, MCP servers, and
  more) plus a manifest at `.claude-plugin/plugin.json`.
  Source: https://code.claude.com/docs/en/plugins (overview page)
- The manifest's only required field is `name`. `description`, `version`, and
  `author` (with `name` required inside it) are common optional fields.
  Source: https://code.claude.com/docs/en/plugins/create.md
- Plugin skills and agents are namespaced as `<plugin-name>:<skill-or-agent-name>`,
  e.g. `/my-first-plugin:hello`. A subagent can also be invoked as
  `@agent-<plugin>:<name>`.
  Sources: https://code.claude.com/docs/en/plugins/create.md,
  https://code.claude.com/docs/en/plugins/components.md

## Plugin directory layout

| Location | Contents |
| --- | --- |
| `.claude-plugin/plugin.json` | The manifest |
| `skills/<name>/SKILL.md` | One skill per directory |
| `agents/<name>.md` | One subagent per file |
| `hooks/hooks.json` | Hook config under a top-level `"hooks"` key, same shape as `settings.json` |
| `.mcp.json` | MCP server definitions |
| `commands/` | Older flat-Markdown skill format; new plugins use `skills/` |

Only `plugin.json` goes inside `.claude-plugin/`; other components placed there
do not load. A `.mcp.json` at `~/.claude/` does not load — the plugin's own
`.mcp.json` lives at the plugin root.
Sources: https://code.claude.com/docs/en/plugins/create.md,
https://code.claude.com/docs/en/plugins/components.md

## Skills

- A skill is a directory containing `SKILL.md` with YAML frontmatter
  (`name`, `description`, optional `disable-model-invocation: true` to stop
  Claude invoking it automatically).
  Sources: https://code.claude.com/docs/en/plugins/create.md,
  https://code.claude.com/docs/en/skills.md
- Once installed, a plugin skill runs as `/<plugin>:<skill>`.
  Source: https://code.claude.com/docs/en/plugins/install.md

## Subagents

- Each Markdown file under `agents/` defines a subagent. Frontmatter supports
  `name`, `description`, `model`, `effort`, `maxTurns`, `tools`, and other
  fields; `permissionMode`, `hooks`, `mcpServers`, and `initialPrompt` are
  ignored in plugin agent files.
  Source: https://code.claude.com/docs/en/plugins/components.md

## Hooks

- `hooks/hooks.json` uses a top-level `"hooks"` key with the same shape as the
  `hooks` object in `settings.json`.
- A `PostToolUse` hook matching `Write|Edit` runs after Claude edits a file:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          { "type": "command", "command": "\"${CLAUDE_PLUGIN_ROOT}/scripts/format.sh\"" }
        ]
      }
    ]
  }
}
```

- Hook processes receive `CLAUDE_PLUGIN_ROOT` and `CLAUDE_PLUGIN_DATA` env vars.
  With no `args`, `command` runs through a shell, so `${CLAUDE_PLUGIN_ROOT}`
  must be quoted. Make hook scripts executable.
  Source: https://code.claude.com/docs/en/plugins/components.md

## MCP servers

- `.mcp.json` at the plugin root declares servers under `mcpServers`, same shape
  as a project `.mcp.json`. `command` + `args` for stdio servers;
  `${CLAUDE_PLUGIN_ROOT}` is substituted in `command`, `args`, and `env`.
- A plugin MCP server appears in `/mcp` as `plugin:<plugin>:<server>` and its
  tools as `mcp__plugin_<plugin>_<server>__<tool>`.
  Source: https://code.claude.com/docs/en/plugins/components.md

## Marketplaces

- A marketplace is a directory or repository containing
  `.claude-plugin/marketplace.json`. Minimal file:

```json
{
  "name": "my-marketplace",
  "owner": { "name": "Your Name" },
  "plugins": [
    { "name": "my-first-plugin", "source": "./plugins/my-first-plugin",
      "description": "A greeting plugin to learn the basics" }
  ]
}
```

- `source` is a path relative to the marketplace root (the directory containing
  `.claude-plugin/`). `..` paths are rejected. The entry `name` must equal the
  plugin manifest's `name`, or installs by name fail.
  Source: https://code.claude.com/docs/en/plugins/create-marketplace.md
- A local marketplace is added with
  `/plugin marketplace add ./my-marketplace` in a session or
  `claude plugin marketplace add ./my-marketplace` in a shell. The shell prints
  `✔ Added marketplace: <name> (declared in user settings)`.
  Source: https://code.claude.com/docs/en/plugins/create-marketplace.md
- Other add sources: GitHub `owner/repo` (optional `#ref`), any git URL,
  a hosted `https://...marketplace.json` URL. `/plugin market` is a shorter
  alias for `/plugin marketplace`.
  Source: https://code.claude.com/docs/en/plugins/install.md

## Installing and managing plugins

- In a session: `/plugin install <name>@<marketplace>` opens the plugin's
  details where you pick a scope (user / project / local). Or browse with
  `/plugin` → **Discover** tab.
- From a shell: `claude plugin install <name>@<marketplace>` (user scope by
  default; `--scope project|local` to change). Prints
  `Installed plugin: <name>@<marketplace> (scope: user)`.
- Verify with `claude plugin list` (`Status: ✔ enabled`) and
  `claude plugin details <name>` (`Component inventory` section).
- Manage with `/plugin` (**Installed** tab: enable/disable/update/uninstall) or
  shell commands `claude plugin enable|disable|uninstall|update|prune`.
- Shell one-step add+install: `claude plugin install <name> --marketplace <src>`
  (v2.1.292+). In-session: `/plugin install <name> --marketplace <src>`
  (v2.1.275+).
  Source: https://code.claude.com/docs/en/plugins/install.md,
  https://code.claude.com/docs/en/plugins/create-marketplace.md

## Development / validation

- `claude plugin validate <path>` checks the manifest and frontmatter of every
  skill, agent, and command; exits 0 on `Validation passed`. `--strict` also
  fails on warnings.
- `claude plugin validate .` in a marketplace directory checks `marketplace.json`.
- Load a plugin for one session without installing:
  `claude --plugin-dir ./my-plugin` (repeatable; accepts a folder of plugins on
  v2.1.265+). After editing files mid-session, run `/reload-plugins`.
- `claude plugin list --plugin-dir ./path` includes a session-only plugin.
- `claude plugin init <name>` scaffolds a skills-directory plugin under
  `~/.claude/skills/` that auto-loads next session.
  Source: https://code.claude.com/docs/en/plugins/create.md

## Security and trust

- A plugin can execute arbitrary code on your machine with your user
  privileges: hooks and monitors run as shell commands outside the sandbox, MCP
  and LSP servers run as processes, and `bin/` is added to the Bash tool's PATH.
- Skills, commands, and agents enter Claude's context as instructions.
- Review before install: `claude plugin marketplace list`, the `/plugin`
  details pane (**Will install** section), and read `hooks/hooks.json`,
  `.mcp.json`, and `bin/` in the plugin source.
- Marketplace tiers: official names include `claude-plugins-official`,
  `claude-code-marketplace`, `agent-skills`, `anthropic-plugins`, and others;
  `claude-community`, `claude-plugins-community`, `healthcare` are community;
  everything else is third-party. A name doesn't guarantee contents.
- After uninstall, cached plugin files remain under
  `~/.claude/plugins/cache/` for 14 days.
  Source: https://code.claude.com/docs/en/plugins/security.md

## The official commit-commands plugin (used in the lab)

- Install id: `commit-commands@claude-plugins-official`. Anthropic's official
  marketplace is added automatically the first time an interactive Claude Code
  terminal session starts.
- Provides `/commit` (commit with an auto-drafted message), `/commit-push-pr`
  (branch + commit + push + `gh pr create`), and `/clean_gone` (delete stale
  local branches). In-session skill form: `/commit-commands:commit`.
- `/commit-push-pr` requires the GitHub CLI (`gh`) authenticated and a remote
  named `origin`.
  Sources: https://code.claude.com/docs/en/plugins/install.md,
  https://github.com/anthropics/claude-plugins-official/tree/main/plugins/commit-commands
