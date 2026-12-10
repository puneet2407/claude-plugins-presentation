# Team FAQ: questions to be ready for

These are the harder questions a team asks when it's deciding whether to adopt
Claude Code plugins: governance, data, cost, upkeep and failure modes.
`docs/QA.md` covers the ten basic questions from the session, and this file
picks up where it leaves off.

Each answer has:

- **Say:** a short answer you can give out loud.
- **Detail:** for follow-ups.
- **Source:** the docs page it comes from.

Facts were checked against code.claude.com on 2026-12-10. Items marked
**[check]** came from a page summary rather than verbatim text, so confirm them
before you quote exact names or numbers. Answers marked **[judgment]** are
recommendations, not documented facts. Say so when you give them.

---

## 1. Rolling it out to the team

### If I commit plugins to the repo, does everyone get them automatically?

**Say:** Not quite. Committing makes the repo *suggest* them, but each person
still installs once per clone.

**Detail:**
- `extraKnownMarketplaces` in `.claude/settings.json` registers the
  marketplace, but only after a teammate accepts the workspace trust dialog for
  the folder. Untrusted folders ignore it silently.
- `enabledPlugins` in the repo doesn't install anything. Each teammate runs
  `claude plugin install <name>@<marketplace> --scope project` once. Until they
  do, `/plugin` › Errors shows the plugin as "isn't installed here."
- Project-scope plugins also run with limits: MCP servers need approval one
  server at a time, background monitors don't load, and MCP bundles are
  skipped.
- If you need everyone to have it without any action, use managed settings
  (next question).

**Source:** https://code.claude.com/docs/en/plugins/org.md,
https://code.claude.com/docs/en/plugins/install.md,
https://code.claude.com/docs/en/plugins/loading.md

### Can IT or an admin force-install, allow or block plugins?

**Say:** Yes, through managed settings, which users can't override.

**Detail:**
- **Force-enable:** `enabledPlugins` with `"name@marketplace": true`. Setting
  it to `false` blocks a plugin at every scope and hides it.
- **Register a marketplace for everyone:** `extraKnownMarketplaces`.
- **Allowlist:** `strictKnownMarketplaces`. An empty list `[]` blocks
  everything, including Anthropic's official marketplace. The allowlist only
  permits sources; it doesn't add any.
- **Blocklist:** `blockedMarketplaces`, which is checked before the allowlist.
- **Stop sideloading:** `disableSideloadFlags` rejects `--plugin-dir` and
  similar flags.
- **Hooks:** `allowManagedHooksOnly` limits hooks to admin-approved ones.
- **How it's delivered:** server-managed settings (needs the Owner role), MDM,
  or a `managed-settings.json` file.

**Source:** https://code.claude.com/docs/en/plugins/org.md (setting names);
https://code.claude.com/docs/en/managed-settings.md (file locations)
**[check: file paths]**

### Can we host our own private marketplace?

**Say:** Yes. A private GitHub or GitLab repo works, and it uses each person's
existing git credentials.

**Detail:**
- Claude Code runs `git` with prompts turned off, so credentials must work
  without prompting:
  - SSH: no passphrase prompt, and the host is in `known_hosts`.
  - HTTPS: a credential helper, e.g. `gh auth login` then `gh auth setup-git`.
- Background auto-updates use the same credentials. Setting `GITHUB_TOKEN` on
  its own does *not* authenticate them; it only helps through a credential
  helper such as `gh`.
- In CI: export a read token as `GH_TOKEN` and run `gh auth setup-git`. The
  default Actions token can't read another repo.
- Your own marketplace has no review step: pushing the
  `.claude-plugin/marketplace.json` publishes it.

**Source:** https://code.claude.com/docs/en/plugins/host-marketplace.md,
https://code.claude.com/docs/en/plugins/install.md

### I have a plugin at user scope but don't want it in one repo. Can I turn it off there?

**Say:** Yes. Set it to `false` in that repo's
`.claude/settings.local.json`, or pick "Disable for me" in `/plugin`.

**Detail:**
- Settings merge with this precedence: local over project over user.
- A plugin force-enabled through managed settings can't be turned off this way.

**Source:** https://code.claude.com/docs/en/plugins/install.md

### Who should own our team plugin? **[judgment]**

**Say:** Treat it like any shared tooling repo: one owning team, changes by
pull request, and a changelog.

**Detail:**
- Put the marketplace in its own repo with branch protection, so a change to a
  hook gets the same review as a change to CI.
- Name an owner in the README. Plugins with no owner go stale as soon as
  CLAUDE.md conventions change.

---

## 2. Security and data

### Does our code go to Anthropic? Is it used for training?

**Say:** Prompts, and the code Claude reads, go to the model over TLS, as in
any Claude Code session. On Team, Enterprise and API plans, that data isn't
used for training unless your organization opts in.

**Detail:**
- **Consumer plans** (Free, Pro, Max): each user chooses whether their data
  is used for training. Retention is 5 years if training is on, 30 days if off.
- **Commercial plans:** 30-day retention by default. Zero data retention is
  available for qualified Enterprise accounts.
- **Telemetry:** metrics exclude code, prompts and file paths, and
  `DISABLE_TELEMETRY=1` turns them off.
- **`/feedback`:** sends the conversation, including code, so tell the team
  not to use it on client work.
- **Local transcripts:** kept 30 days by default (`cleanupPeriodDays`).

**Source:** https://code.claude.com/docs/en/data-usage.md

### Does a plugin send anything extra to Anthropic?

**Say:** Not that the docs describe. Skills and agents join Claude's context
like any other instructions. Hooks and MCP servers run on your machine.

**Detail:**
- What a hook or MCP server *itself* sends depends on its code. A third-party
  MCP server could call any API it likes, so read it before installing.
- Admins can track plugin installs through OpenTelemetry events
  (`claude_code.plugin_installed`, `claude_code.plugin_loaded`).

**Source:** https://code.claude.com/docs/en/plugins/security.md,
https://code.claude.com/docs/en/plugins/org.md

### Could a malicious plugin steal secrets or damage my machine?

**Say:** Yes, which is why we review before installing. Hooks, MCP servers
and `bin/` run as you, outside the sandbox.

**Detail:**
- **Before installing:** read `hooks/hooks.json`, `.mcp.json` and `bin/`, and
  check the "Will install" summary in `/plugin`.
- **Prefer** official marketplaces or your team's own. A marketplace's name
  alone doesn't guarantee what's in it.
- **Admin controls:** an allowlist, `allowManagedHooksOnly`, and
  `disableSideloadFlags` (all in the managed-settings answer above).
- **After uninstall:** cached files stay in `~/.claude/plugins/cache/` for
  14 days.

**Source:** https://code.claude.com/docs/en/plugins/security.md

### How do we give a plugin an API token without committing it?

**Say:** Use `userConfig` with `sensitive: true`. Claude Code asks each user
for the token and keeps it in the system's secure credential store, not in
settings files.

**Detail:**
- Values reach MCP config, LSP config and exec-form hook `args` through
  `${user_config.KEY}`. Hooks also get a `CLAUDE_PLUGIN_OPTION_<KEY>`
  environment variable.
- In skill and agent text, a sensitive value appears as a placeholder, so the
  model never sees it.
- Shell-form hook commands can't use `${user_config.*}`.

**Source:** https://code.claude.com/docs/en/plugins/manifest-reference.md

### Can a skill be tricked into doing something harmful by text in the repo?

**Say:** Skills are instructions, so content Claude reads can influence it,
just as in a normal session. That's why permission prompts and hooks matter:
a hook enforces rules the model can't talk its way around.

**Detail:**
- The safety-guardrails demo shows exactly this. The force-push and `.env`
  blocks work no matter what any prompt or file says.
- **[judgment]** For anything risky, enforce it with a PreToolUse hook rather
  than by asking politely in a skill.

---

## 3. Cost and performance

### How much context do plugins use?

**Say:** For skills, only the name and description are loaded on every turn.
The full text loads when the skill is used. `claude plugin details <name>`
shows the token estimate.

**Detail:**
- The skill listing is capped at about 1% of the context window, and each
  entry at 1,536 characters. Keep each `SKILL.md` under 500 lines.
  **[check]**
- Combined subagent descriptions over 15,000 tokens trigger a startup warning.
- MCP servers add their tool definitions.
- There's no documented limit on how many plugins you can install, but every
  one adds to the always-on cost.

**Source:** https://code.claude.com/docs/en/skills.md,
https://code.claude.com/docs/en/sub-agents.md,
https://code.claude.com/docs/en/plugins/install.md

### Will hooks slow everything down?

**Say:** Only as much as the script does. Keep hooks fast and narrow.

**Detail:**
- The default timeout for command hooks is 600 seconds. Set `timeout` lower
  for anything you run often.
- A matcher such as `"Write|Edit"` keeps a hook off unrelated tools.
- If a hook times out, it's cancelled. On PreToolUse, a timeout doesn't block
  the call unless `onFailure` is set to `"block"`. **[check]**

**Source:** https://code.claude.com/docs/en/hooks.md

### Can a skill or agent use a cheaper model?

**Say:** Yes. Agents and skills take a `model` field: `haiku`, `sonnet`,
`opus`, a full model ID, or `inherit`.

**Detail:**
- **[judgment]** A good split is Haiku for a fast lookup agent and the main
  model for review and debugging.
- Plugin agents ignore `hooks`, `mcpServers` and `permissionMode` in their
  frontmatter.

**Source:** https://code.claude.com/docs/en/sub-agents.md,
https://code.claude.com/docs/en/skills.md **[check: skills `model` field]**

### How do we know it's worth it? **[judgment]**

**Say:** Pick one repetitive task, measure it for a month, and decide from
the numbers.

**Detail:**
- **Good first targets:** review-comment round trips, time to write release
  notes, onboarding time to a first PR.
- **Enterprise:** has a plugins analytics endpoint for adoption figures.
  **[check: `GET /v1/organizations/analytics/plugins`]**
- Don't claim a productivity number you haven't measured.

---

## 4. Maintenance

### How do updates work, and can we pin a version?

**Say:** If `plugin.json` has a `version`, users stay on it until you change
that string. If there's no version, they follow git commits. You can pin a
tag or commit.

**Detail:**
- **Pin:** `your-org/plugins#v1.2.0` when adding the marketplace, or a `ref`
  or `sha` on the plugin source.
- **Auto-update:** on by default for official marketplaces, off for everything
  else, including your own. Users toggle it in `/plugin` › Marketplaces, or
  admins set `autoUpdate`.
- **Manual update:** `claude plugin update <name>@<marketplace>`.
- **[judgment]** Set `version` and bump it on purpose, so a half-finished
  push never reaches the team.

**Source:** https://code.claude.com/docs/en/plugins/loading.md,
https://code.claude.com/docs/en/plugins/host-marketplace.md

### What if two plugins have a skill with the same name?

**Say:** No clash. Plugin skills are namespaced, so `/a:review` and
`/b:review` both work.

**Detail:**
- Personal and project skills without a plugin prefix resolve in this order:
  enterprise, then personal, then project.
- For agents with the same name, managed agents win, then `.claude/agents/`,
  then `~/.claude/agents/`, with plugin agents last.
- A `--plugin-dir` plugin silently replaces an installed plugin with the same
  name for that session. **[check]**

**Source:** https://code.claude.com/docs/en/skills.md,
https://code.claude.com/docs/en/sub-agents.md,
https://code.claude.com/docs/en/plugins/loading.md

### How do we test a plugin before shipping it?

**Say:** Run `claude plugin validate --strict`, then try it for a session
with `claude --plugin-dir`, then roll it out at local or project scope before
user scope.

**Detail:**
- `validate` checks the manifest and every skill and agent's frontmatter.
- `/reload-plugins` picks up edits mid-session.
- **[judgment]** Keep a small fixture repo, like orders-demo, with a known bug,
  and re-run the skills on it after every change. Judge the results by their
  structure.

**Source:** https://code.claude.com/docs/en/plugins/create.md

### Should this be a plugin or just CLAUDE.md?

**Say:** Use CLAUDE.md for the rules, and a plugin for the workflows that
apply them.

**Detail:**
- CLAUDE.md is always loaded and belongs to one repo.
- A plugin brings versioned skills, agents, hooks and tools, and can be shared
  across repos.
- The review skill in the demo *reads* CLAUDE.md, so the two work together.

### Do hooks work on Windows?

**Say:** Yes. They run through Git Bash if it's installed, otherwise
PowerShell. Scripts should be cross-platform, so prefer Python or Node over
bash-only scripts.

**Detail:** Without Git Bash, any exit code other than 0 or 2 from a
PreToolUse hook counts as a failure. **[check]**

**Source:** https://code.claude.com/docs/en/hooks.md

---

## 5. Trust in the output

### It gave a different answer the second time. How can we rely on it?

**Say:** The wording changes from run to run, but a good skill makes the
*structure* consistent. Hooks are fully deterministic. Use the model for
judgment and hooks for rules.

**Detail:**
- **[judgment]** Anything that must always happen, such as formatting or
  blocking a command, belongs in a hook.
- **[judgment]** Anything that needs judgment, such as a review or a root
  cause, goes in a skill, and a human signs off.

### Will it commit or push without asking?

**Say:** Only with permissions you've granted. Normal permission prompts
still apply, and a PreToolUse hook can block specific commands outright.

**Detail:** Commands like `/commit-push-pr` *do* commit and push, because
that's their job. Read the skill before you run it.

### Will the review skill replace code review?

**Say:** No. It does a consistent first pass so reviewers can spend their
time on design and judgment. A human still approves. (See also
`docs/QA.md` #5.)

---

## 6. Answers to have ready when you don't know

- "I don't know. I'll check the docs and add the answer to our team FAQ."
- "That depends on our plan and admin settings. I'll confirm with whoever owns
  our Claude setup."
- "Let's try it on the demo repo right now." (Only if you're ahead of time.)

Never guess a setting name or number on the spot. The docs change often.
