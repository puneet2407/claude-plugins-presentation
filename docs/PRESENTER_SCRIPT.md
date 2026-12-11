# Presenter script: Exploring Claude plugins for developer productivity

This is the word-for-word script for the 90-minute session. It follows the
interactive deck (https://claude.ai/artifact/5vjULo8UcpwN1z8kMr8Bm5) slide by slide.
The timings match `docs/RUNBOOK.md`.

How to read it:

- **Plain text** is what you say. Don't read it aloud word for word; it is
  there so you never get stuck.
- **[CLICK]** means advance one step on the slide.
- **[DO]** means an action at the keyboard.
- **[IF]** is what to do when something goes off-script.

Spoken pace is about 130 words a minute. The talk section is written to fit
its 20 minutes with a little slack.

---

## Before the room fills (T-15 min)

[DO] Run `./scripts/preflight.sh` from the kit root. All checks should pass.
[DO] Check `claude plugin list` shows `team-dev-toolkit` and, if you plan the
tour, the four demo plugins. If the demo plugins are missing, install them
from the kit root (local, so no venue Wi-Fi needed):

```bash
claude plugin marketplace add .
claude plugin install team-conventions@team-demo-plugins
claude plugin install safety-guardrails@team-demo-plugins
claude plugin install onboarding-buddy@team-demo-plugins
claude plugin install team-tickets@team-demo-plugins
```
[DO] Open the deck in the browser, full screen, on slide 1. Open a terminal
in `repo/orders-demo` on branch `feature/discounts` with a clean `git status`.
[DO] Make the terminal font large enough to read from the back row.

---

# Part 1: Opening (0:00–0:07)

## Slide 1 · Cover (0:00–0:05)

> Good morning, everyone, and thanks for coming. For the next 90 minutes
> we're going to look at Claude Code plugins: what they are, what goes inside
> one, how a team installs and shares them, and then we'll watch them work on
> a real repository.
>
> The plan is: about 20 minutes of me talking, 30 minutes of live demo, and
> then 20 minutes where *you* install a plugin and use it yourself. We'll
> finish with questions.
>
> One house rule before we start, for the lab: no secrets and no client data
> in anything you try today, and read every change Claude proposes before
> you accept it. That last one is a good habit generally, and you'll see me
> do it in the demos.

## Slide 2 · Agenda (0:05–0:07)

> Here's how the time breaks down. The bars are to scale, and the amber ones
> are hands-on time. Half the session is you either watching plugins work or
> using one yourself.
>
> Talk first: what a plugin is, how it gets to you, when to build one, and
> how to trust one. Then three live demos on the same repo: code review,
> debugging and release notes. Then the lab. In the last block there's an
> optional ten-minute tour of four small demo plugins. If you have lots of
> questions, I'll skip it, so don't hold your questions for later.
>
> Everything I do today is written down in the kit, so if a demo misbehaves,
> we have a backup.

---

# Part 2: The problem (0:07–0:10)

## Slide 3 · Three daily pains

> Let's start with why you'd want this at all. I see three pains on almost
> every team.

[CLICK]

> One: you type the same instructions every time. Your review checklist,
> your commit message conventions, the format your release notes use. You
> explain them to Claude in every new session. That's what *skills* fix.

[CLICK]

> Two: knowledge lives in one person's head. Every team has the reviewer
> who just knows the rules. That person can't review every PR, and that
> knowledge doesn't scale. *Agents*, plus a good CLAUDE.md, are how you
> write it down so Claude can apply it.

[CLICK]

> Three: setup doesn't travel. Someone configures a great hook or connects
> an MCP server on their laptop, and it never reaches anyone else. A plugin
> makes that one install.

[CLICK]

> Quick show of hands: which of these hurts most on your team? Number one?
> Number two? Number three?

[DO] Note the winning answer. Mention it again during the demo that
addresses it.

---

# Part 3: What a plugin is (0:10–0:15)

## Slide 4 · A plugin is a folder

> So what is a plugin? It's a folder that Claude Code loads as one unit.
> Four things make it a plugin.
>
> It packages components: skills, agents, hooks, MCP servers, and a few
> more. It has a manifest, `plugin.json`, inside a `.claude-plugin` folder,
> which names it. It's namespaced, so its skills run as
> `/team-dev-toolkit:review` and two plugins can both have a "review"
> without clashing. And it installs once from a marketplace, which gives you
> updates and sharing for free.
>
> On the right is the real manifest from today's kit. Notice that only
> `name` is required. Claude Code finds everything else by looking at the
> folder layout.
>
> Worth saying: every one of those components also works on its own,
> outside a plugin. A plugin is how you *ship* them together.

## Slide 5 · Anatomy of a real plugin

> Here's what that folder looks like for the plugin we'll use in the demo,
> team-dev-toolkit.

[CLICK]

> The one thing inside `.claude-plugin` is the manifest. Everything else
> sits *beside* it, not inside it. That's the most common mistake people
> make.

[CLICK]

> Skills: one folder per skill, each with a `SKILL.md`. This plugin has
> three: review, debug and release-notes.

[CLICK]

> Agents: `reviewer.md` is a subagent. The review skill hands the diff to it.

[CLICK]

> Hooks: `hooks.json` plus a script. This one runs a formatter after every
> file write or edit.

[CLICK]

> And an optional MCP config. This one ships disabled because it would need
> a GitHub token.
>
> `claude plugin validate` checks this layout. On this plugin it finds three
> skills, one agent and one hook.

## Slide 6 · Four kinds of component

> If you remember one thing from this slide, make it this split. Skills and
> agents are *instructions*: they steer what Claude decides to do. Hooks and
> MCP servers are *code*: they run on your machine.
>
> A skill runs on demand, either when you type it or when Claude decides
> it's relevant. An agent runs when Claude delegates work to it, with its own
> context and its own list of allowed tools. A hook runs automatically on a
> lifecycle event, every time, whether or not anyone asks. And an MCP server
> runs for the whole session and gives Claude new tools, like your ticket
> tracker or your database.
>
> Plugins can also carry LSP servers, monitors and a `bin` folder. Any mix
> is fine. Every example at the bottom of these cards is something real in
> today's kit.

## Slide 7 · A skill is a Markdown file

> Let's look inside each kind, starting with skills. This is the real review
> skill, trimmed.

[CLICK]

> The `name` becomes the command: `/team-dev-toolkit:review`.

[CLICK]

> The `description` is the important part. Only the name and description
> sit in Claude's context all the time; the full body loads when the skill
> is used. So the description is how Claude decides to use the skill without
> being asked. Say what it does and *when* to use it. That's also why skills
> are cheap to have installed.

[CLICK]

> If you don't want Claude to run a skill on its own, set
> `disable-model-invocation: true`. Our standup skill does that: it only
> runs when somebody types it.

[CLICK]

> And the body is just plain steps. `$ARGUMENTS` passes in whatever the user
> typed after the command.

## Slide 8 · Hooks

> Hooks are the part Claude can't talk its way past. The flow is: Claude
> picks a tool, say Bash. *Before* it runs, a PreToolUse hook gets the call
> as JSON. If the hook exits with code 2, the call is blocked, and whatever
> the hook printed is shown to Claude as the reason. After the tool runs, a
> PostToolUse hook can format, log or check.
>
> On the right is one of today's demo plugins, safety-guardrails, blocking a
> force-push to main. The block message is the real text from the script.
>
> Our team-dev-toolkit uses the other end: after every Write or Edit, it runs
> the formatter.

[IF] Someone asks about safety: "Good question. Hooks run outside the
sandbox with your privileges, which is exactly why we'll talk about reading
them before you install. That's two slides from now."

## Slide 9 · MCP servers

> MCP servers give Claude new tools, live. This one is from the team-tickets
> demo plugin. It's a 93-line Python server with no dependencies that reads a
> sample tickets file and exposes two tools: list tickets and get ticket.
>
> Note `${CLAUDE_PLUGIN_ROOT}`. It points at wherever the plugin ended up
> after install, so the path works on everyone's machine.
>
> The server starts with the session, and `/mcp` shows it connected. The
> pick-up-ticket skill calls it, reads the acceptance criteria and plans the
> work, but doesn't write code until you say go. In real life, this is where
> you'd plug in Jira, Linear or GitHub Issues.

---

# Part 4: How plugins reach you (0:15–0:17)

## Slide 10 · Marketplaces

> How does a plugin get to you? Through a marketplace. A marketplace is a
> catalog: a git repo or a folder with a `marketplace.json` that lists
> plugins and where each one lives. You pick a plugin as
> `name@marketplace`, and install it at a scope we'll see in a moment.

[CLICK]

> Anthropic's official marketplace is added for you and auto-updates.

[CLICK]

> Anything else, including your own, is a git repo or a local folder.
> Today's kit has two: one with team-dev-toolkit and one with the four demo
> plugins. Both are local folders, so the demo needs no network.

## Slide 11 · Installing

> Installing is two commands. Inside a session: `/plugin marketplace add`,
> then `/plugin install`. Or open `/plugin` and browse; it shows you a
> "Will install" summary before you confirm.
>
> From the shell, `claude plugin install` does the same thing, which is
> handy for scripts and onboarding docs. And while you're building one,
> `--plugin-dir` loads a folder for one session without installing it.
>
> The terminal replays the real output from building this kit. If you
> install mid-session, `/reload-plugins` picks it up.

## Slide 12 · Install scopes

> When you install, you pick who gets it. *Local* is just you in this repo,
> written to a settings file git ignores, which is good for trying things.
> *Project* is everyone in the repo, because it's written to
> `.claude/settings.json`, which you commit. *User* is you, in every
> project.

[CLICK]

> Rule of thumb: install at the narrowest scope that works.
>
> Remember pain number three, setup that doesn't travel? Project scope is the
> fix. Commit that settings file, and every teammate who opens the repo is
> offered the same plugins. Organizations can go further and require plugins
> through managed settings.

---

# Part 5: When to build one (0:17–0:21)

## Slide 13 · Plugin or standalone?

> Do you always need a plugin? No. Stay standalone when something serves one
> project or only you, when you're still experimenting, or when it's a quick
> personal automation. A skill in `.claude/skills`, a hook in settings, done.
>
> Make it a plugin when several pieces should ship and version together,
> when teammates or many projects need the same setup, or when you want
> updates instead of copy-paste.

[CLICK]

> And starting standalone costs nothing. Later, you move the same files into
> a plugin folder, and they just gain a name prefix.

[IF] Asked how to start one: "`claude plugin init` scaffolds a starter
plugin."

## Slide 14 · Plugins live inside your dev loop

> Where do plugins help day to day? Not as a new workflow. They take the
> repetitive parts of the one you already have: write code, a plugin checks
> it, you review, you ship.

[CLICK] ×5, one line each:

> Review: a skill checks your diff against CLAUDE.md.
> Debug: a skill reproduces a failing test and finds the cause.
> Release notes: a skill summarizes what merged.
> Hooks: the formatter runs after every edit, always.
> MCP: live access to your tracker or database.
>
> The first three are exactly what you'll see in the demo in a few minutes.

## Slide 15 · Practical use cases

> Some use cases you'll see in the wild. commit-commands is an official
> Anthropic plugin; it gives you `/commit` and friends, and you'll install it
> yourselves in the lab.
>
> Team review that encodes your CLAUDE.md rules, so every PR gets the same
> first pass. Release notes from git history. Debug assistants that start from
> the failing test.
>
> Onboarding is the one I like most: a new hire gets the team's whole setup in
> one install, plus a guided tour of the code. And admins can pre-install or
> require plugins for the whole organization.

---

# Part 6: Trust (0:21–0:24)

## Slide 16 · A plugin runs with your privileges

> Now the honest part. Plugins are powerful because they run with *your*
> privileges. Hooks, MCP servers, LSP servers and anything in `bin` run as
> code, outside the sandbox, as you. Skills and agents are instructions:
> they change what Claude decides to do.
>
> So before you install:

[CLICK]

> Read `hooks.json`, `.mcp.json` and anything in `bin`.

[CLICK]

> Check where it came from: `claude plugin marketplace list`.

[CLICK]

> `claude-plugins-official` is Anthropic's. Everything else is third-party,
> including mine today.

[CLICK]

> And read the "Will install" summary in `/plugin` before you confirm. If you
> lose trust in a plugin, uninstall it.

## Slide 17 · Six habits

> Six habits that keep plugins maintainable. Start small: one skill, one job.
> Write skills against CLAUDE.md, so reviews stay consistent. Keep secrets
> out: a plugin can ask for a token through `userConfig` marked sensitive,
> instead of hardcoding it. Validate before you share: `claude plugin validate
> --strict`. Use the narrowest scope. And measure the cost:
> `claude plugin details` shows the token estimate per component.
>
> That's the talk. Let's see it work.

---

# Part 7: Live demo (0:25–0:55)

## Slide 18 · Demo intro (0:25)

> Everything from here is on a real repo: orders-demo, a small TypeScript
> orders service with four branches. `main` is clean, five tests pass.
> `feature/discounts` has a planted bug and a style violation, and one test
> fails; that's demos one and two. `solution/discounts` is my answer key.
> `history/release` has nine PR-style merges for demo three.
>
> One rule while you watch: judge the output by its *structure*, not its
> exact words. AI output varies from run to run. If I ran this twice, the
> wording would change. The structure shouldn't.

[DO] Switch to the terminal. `cd repo/orders-demo && claude`.

## Slide 19 · Demo 1: Code review (0:25–0:33)

> I'm on feature/discounts. I'm going to ask for a review, with no other
> instructions.

[DO] `/team-dev-toolkit:review`

While it runs:

> Watch what it does on its own. It reads the diff, it reads CLAUDE.md,
> and then it hands the detail to the reviewer agent. I didn't tell it about
> our rules; the skill did.

When it finishes, walk the output:

> Bugs first. The discount is applied twice, so a 10% discount on 100 gives
> 81 instead of 90. Then style: there's a `console.log`, and our CLAUDE.md
> says that's a hard no. Each finding has a file, a line and a suggested fix,
> and there's a verdict at the end.

[IF] It misses the bug: "Check `src/discount.ts` line by line; the discount
is applied to an already-discounted value." If it still misses, go to the
recovery slide.

> If pain number two won the vote, this is your answer: the reviewer who
> "just knows", written down.

## Slide 20 · Demo 2: Debug (0:33–0:45)

> Same branch. First let's see the failure for ourselves.

[DO] `npm test`

> One failing test: applies a 10% discount to a 100 total. Expected 90,
> got 81. Now the debug skill.

[DO] `/team-dev-toolkit:debug`

While it runs:

> It runs the failing test itself, rather than trusting me.

When it finishes:

> A good result: the root cause in two sentences, pointing at `applyDiscount`
> in `src/discount.ts`, and the smallest fix that leaves the test alone.
>
> And this is the key moment. I'm going to read the proposed change out loud
> before I accept it.

[DO] Read the change aloud.

> The skill told me what it would do. I decide.

[DO] Optional: accept, run `npm test`, show it green, then `git checkout .`
to undo. Don't commit.

## Slide 21 · Demo 3: Release notes (0:45–0:52)

> Last demo: same plugin, different state of the repo.

[DO] `git checkout history/release`, then `git log --oneline -12`.

> There are nine "Merge pull request" commits. Writing notes for these is
> exactly the job nobody wants.

[DO] `/team-dev-toolkit:release-notes`

> A good result is grouped under Features, Fixes and Chores, each line under
> about 15 words. Features: CSV export, money formatting, status labels.
> Fixes: the createdAt date fix. Chores: editorconfig, license, README.
>
> Notice that nothing here is hardcoded. It works from the git history and
> the conventions in the skill.

[DO] `git checkout main` to leave the repo clean (0:52–0:55).

> That's the toolkit: three skills, an agent and a hook, one install. Now
> it's your turn.

---

# Part 8: Hands-on lab (0:55–1:15)

## Slide 22 · Your turn

> You've got twenty minutes and three tasks. The worksheet is in
> `docs/LAB_WORKSHEET.md`.
>
> Task one, about five minutes: install commit-commands from the official
> marketplace. `/plugin install commit-commands@claude-plugins-official`.
> Check that `/commit-commands:commit` shows up. On older versions it's just
> `/commit`, and the worksheet covers both.
>
> Task two, about five minutes: make a small scratch change in any repo, run
> the commit command, and *read* what it staged and wrote.
>
> Task three, about ten minutes: take a prompt from the worksheet and adapt
> it to something in your own code.
>
> Same house rule: no secrets, no client data, read every change. I'll come
> around; put your hand up if you're stuck.

[DO] Circulate. Use `docs/LAB_ANSWER_KEY.md` for hints.

[IF] The official marketplace is unreachable: "Install team-dev-toolkit from
`./plugin-marketplace` instead and try the three skills you just saw."

At 1:13:

> Two minutes left. Finish what you're on.

---

# Part 9: Demo-plugins tour (1:15–1:25, optional)

Skip this if the room has a lot of questions. Running it cuts Q&A to five
minutes. Short on time? Do only steps 3 and 5.

## Slide 23 · Four demo plugins, one per component

> Before questions, a quick tour of four tiny plugins, one for each kind of
> component, so you can see each in isolation.

[CLICK] **1 · Browse (1 min)**

[DO] `/plugin` › Marketplaces › team-demo-plugins › open safety-guardrails.

> This is the "Will install" summary I told you to read. Here it is, listing
> exactly what this plugin adds.

[CLICK] **2 · Skills (2 min)**

[DO] Stage a small change. Ask: "write a commit message for what I've
staged".

> I didn't name a skill. Claude picked up commit-message from its
> description.

[DO] `/team-conventions:standup`

> This one only runs when called, because it sets
> `disable-model-invocation`.

[CLICK] **3 · Hooks (2 min)**

[DO] Ask: "show me what's in .env".

> Blocked, by the PreToolUse hook. Claude can't talk past it. There doesn't
> even need to be a `.env` file.

[DO] Edit a file, then show `edits.log` under `~/.claude/plugins/data/`.

> And that's the PostToolUse side: every edit is logged.

[CLICK] **4 · Agent (3 min)**

[DO] `/onboarding-buddy:tour`

> The codebase-guide agent has only Read, Grep and Glob. It can look, but it
> can't change anything. That's the onboarding tour from the use-cases slide.

[CLICK] **5 · MCP (2 min)**

[DO] `/mcp` to show `plugin:team-tickets:tickets` connected, then
`/team-tickets:pick-up-ticket DEV-103`.

> It fetched the ticket through the MCP server, read the acceptance criteria
> and planned the work, and it's waiting for me before it writes any code.

[DO] Afterwards: `git checkout . && git checkout main`.

[IF] DEV-101 comes up: it needs a login endpoint orders-demo doesn't have,
which is why we use DEV-103.

If people want to try these later:

> All four are on GitHub. Add the marketplace with
> `claude plugin marketplace add puneet2407/claude-plugins-presentation`,
> then install any of them as `<name>@team-demo-plugins`. The commands are
> in `DEMO_PLUGINS.md`.

---

# Part 10: Q&A and close (1:25–1:30, or 1:15–1:30 without the tour)

## Slide 24 · Questions people ask

> What questions do you have?

If the room is quiet, click through the prompts:

[CLICK] **How is this different from chat or Copilot?**

> Chat answers questions. A plugin changes what the tool *does* in your repo:
> skills, agents, hooks and tools, the same for the whole team.

[CLICK] **Is it safe?**

> It runs with your privileges, so read `hooks.json`, `.mcp.json` and `bin`
> first, and prefer official or team marketplaces.

[CLICK] **What does it cost?**

> There's no per-plugin fee. Skills add tokens when they're used, and
> `claude plugin details` shows the estimate.

[CLICK] **Can I build my own?**

> Yes. It's a folder with a `plugin.json`. `claude plugin init` scaffolds
> one, and `--plugin-dir` lets you test it.

[IF] "Will this replace reviewers?": "No. It does the first pass
consistently; people still make the judgment calls."

Ten questions with fuller answers are in `docs/QA.md`.

## Slide 25 · Team FAQ (optional)

Show this when the questions turn to adopting plugins as a team, or skip it
if time is short. The cards appear on arrival; click once per card for its
answer.

> These are the questions I'd expect from us once we talk about actually
> adopting this.

[CLICK] **Rollout**

> Committing plugins to the repo suggests them; each of us still installs
> once per clone. If we want it automatic, an admin can force-install.

[CLICK] **Governance**

> Admins can allowlist or block marketplaces and force-enable plugins
> through managed settings.

[CLICK] **Data**

> On Team, Enterprise and API plans our code isn't used for training unless
> the org opts in. It still goes to the model, like any session.

[CLICK] **Secrets**

> A plugin asks for tokens through `userConfig` marked sensitive, and
> they're kept in the system credential store, not in the repo.

[CLICK] **Updates**

> If a plugin sets a version, everyone stays on it until it's bumped. Our
> own marketplace won't auto-update unless we turn that on.

[CLICK] **Reliability**

> The wording changes between runs, but the skill fixes the structure.
> Anything that must always happen goes in a hook.

> The full answers, with sources, are in `docs/TEAM_FAQ.md`.

[IF] Asked something not on the card: "I'll check and add it to the team
FAQ." Don't guess setting names live.

## Slide 27 · Wrap-up

> To wrap up. Start with one skill, and add hooks and MCP when you've proved
> you need them. Review before you install, because plugins run as you. And
> next: the docs are at code.claude.com/docs/en/plugins, and everything you
> saw today is in the kit's README, along with a command cheat sheet.
>
> I'll send a follow-up email with the links. Please fill in the feedback
> form; it takes two minutes and it shapes the next session.
>
> Thanks, everyone.

[DO] After the session, uninstall the demo plugins using the commands in
`DEMO_PLUGINS.md`.

---

## Slide 26 · Recovery (presenter only)

Jump here only if something breaks. Say:

> Live demos, right? Let me show you the quick fix, because this is a useful
> thing to know anyway.

| Symptom | First move |
|---|---|
| Skill not found | `/reload-plugins`, then the `/plugin` Installed tab |
| Plugin not installed | `claude plugin install team-dev-toolkit@team-dev-marketplace` |
| Test doesn't fail on feature/discounts | `git status` must be clean; run `scripts/reset.sh` |
| Output has the wrong structure | Re-prompt narrowly, then play the recorded video |
| `.env` read not blocked (tour) | Check safety-guardrails is enabled and `python3` is on PATH |
| tickets server missing in `/mcp` | Check `python3` is on PATH, then `/reload-plugins` |
| Demo plugin not installed (tour) | From the kit root: `claude plugin marketplace add .`, then `claude plugin install <name>@team-demo-plugins` |

Worst case, walk the slides and open the plugin files in the editor:

> The structure is the lesson. Here's the actual skill file, and here's the
> hook, so you can see exactly what would have run.

Full table: `docs/RECOVERY.md`.
