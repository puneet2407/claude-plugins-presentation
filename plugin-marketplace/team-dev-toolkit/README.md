# team-dev-toolkit

A small team plugin for the Claude plugins demo. It packages three skills, one
reviewer subagent, and a post-edit formatting hook into a single installable
unit.

## Components

| Component | Kind | What it does |
| --- | --- | --- |
| `review` | skill | Reviews the current branch diff against `CLAUDE.md`; bugs first, style second, with file/line/fix per finding |
| `debug` | skill | Reproduces a failing test, finds the root cause, explains it in two sentences, proposes the smallest fix |
| `release-notes` | skill | Summarizes merged changes grouped under Features / Fixes / Chores, each line under 15 words |
| `reviewer` | subagent | Focused diff reviewer the `review` skill delegates to |
| post-edit hook | hook | Optionally runs the project's own `lint:fix` or `format` npm script after each Write/Edit; requires explicit opt-in |

## Install

From the repo that contains `plugin-marketplace/`:

```bash
claude plugin marketplace add ./plugin-marketplace
claude plugin install team-dev-toolkit@team-dev-marketplace
```

Or inside a Claude Code session:

```text
/plugin marketplace add ./plugin-marketplace
/plugin install team-dev-toolkit@team-dev-marketplace
```

The post-edit hook skips project npm scripts by default because they execute
repository-controlled code. To enable them, set
`TEAM_DEV_TOOLKIT_ALLOW_PROJECT_SCRIPTS=1` when launching Claude Code, and only
do so for projects you trust:

```bash
TEAM_DEV_TOOLKIT_ALLOW_PROJECT_SCRIPTS=1 claude --plugin-dir ./plugin-marketplace/team-dev-toolkit
```

Without a marketplace, for a quick test:

```bash
claude --plugin-dir ./plugin-marketplace/team-dev-toolkit
```

## Invoke

```text
/team-dev-toolkit:review            # while on feature/discounts in orders-demo
/team-dev-toolkit:debug             # with the failing discount test
/team-dev-toolkit:release-notes     # on history/release
```

## Optional: GitHub MCP server

`.mcp.json.example` shows a read-only GitHub MCP connection using GitHub's
remote MCP endpoint. It is **not** loaded by default — copy it to `.mcp.json`
inside this plugin directory and replace `<YOUR_GITHUB_TOKEN>` with a
fine-grained token that has read-only repository access. The demo does not
need it.
