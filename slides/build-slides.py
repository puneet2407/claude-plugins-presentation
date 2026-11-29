#!/usr/bin/env python3
"""Build the 20-minute PowerPoint deck for the session.

Usage:
    python3 slides/build-slides.py

Requires python-pptx. If it is missing, the script creates a venv at
slides/.venv and re-runs itself inside it.

Output: slides/claude-plugins-session.pptx (16:9, 12 slides, speaker notes).
"""

import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "claude-plugins-session.pptx")

try:
    from pptx import Presentation
    from pptx.util import Inches, Pt
    from pptx.dml.color import RGBColor
    from pptx.enum.text import PP_ALIGN
except ImportError:
    venv = os.path.join(HERE, ".venv")
    py = os.path.join(venv, "bin", "python")
    if not os.path.exists(py):
        subprocess.check_call([sys.executable, "-m", "venv", venv])
        subprocess.check_call([py, "-m", "pip", "install", "-q", "python-pptx"])
    os.execv(py, [py, os.path.abspath(__file__)])

# ---------------------------------------------------------------- design ----

DARK = RGBColor(0x1F, 0x1F, 0x2E)      # near-black blue
DARK2 = RGBColor(0x2A, 0x2A, 0x3C)
ACCENT = RGBColor(0xE8, 0xA3, 0x3D)    # warm amber
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
INK = RGBColor(0x22, 0x22, 0x2B)
MUTED = RGBColor(0x5A, 0x5A, 0x66)
CODE_BG = RGBColor(0xF2, 0xF2, 0xF6)

FONT = "Calibri"
MONO = "Consolas"

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
BLANK = prs.slide_layouts[6]


def _bg(slide, color):
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = color


def _box(slide, l, t, w, h):
    tb = slide.shapes.add_textbox(Inches(l), Inches(t), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    return tf


def _para(tf, text, size, color, bold=False, mono=False, first=False,
          align=PP_ALIGN.LEFT, space_after=6):
    p = tf.paragraphs[0] if first and not tf.paragraphs[0].runs else tf.add_paragraph()
    p.alignment = align
    p.space_after = Pt(space_after)
    run = p.add_run()
    run.text = text
    f = run.font
    f.name = MONO if mono else FONT
    f.size = Pt(size)
    f.bold = bold
    f.color.rgb = color
    return p


def add_title_slide(title, subtitle, notes):
    s = prs.slides.add_slide(BLANK)
    _bg(s, DARK)
    tf = _box(s, 0.9, 2.2, 11.5, 2.6)
    _para(tf, title, 40, WHITE, bold=True, first=True)
    _para(tf, subtitle, 22, ACCENT)
    _para(tf, "90-minute peer session  ·  live demo + hands-on lab", 16, MUTED)
    tf2 = _box(s, 0.9, 6.6, 11.5, 0.5)
    _para(tf2, "claude-plugins-demo-kit", 14, MUTED, mono=True, first=True)
    s.notes_slide.notes_text_frame.text = notes
    return s


def add_content_slide(title, bullets, notes, kicker=None):
    s = prs.slides.add_slide(BLANK)
    _bg(s, WHITE)
    # accent bar
    bar = s.shapes.add_shape(1, Inches(0), Inches(0), Inches(13.333), Inches(0.16))
    bar.fill.solid()
    bar.fill.fore_color.rgb = ACCENT
    bar.line.fill.background()
    tf = _box(s, 0.7, 0.45, 12.0, 1.0)
    if kicker:
        _para(tf, kicker.upper(), 13, ACCENT, bold=True, first=True)
    _para(tf, title, 30, INK, bold=True, first=not kicker)
    body = _box(s, 0.85, 1.75, 11.8, 5.3)
    first = True
    for b in bullets:
        kind = "bullet"
        text = b
        if isinstance(b, tuple):
            kind, text = b
        if kind == "code":
            _para(body, text, 18, INK, mono=True, first=first, space_after=10)
        elif kind == "head":
            _para(body, text, 20, INK, bold=True, first=first, space_after=2)
        elif kind == "sub":
            _para(body, "   • " + text, 18, MUTED, first=first, space_after=4)
        else:
            _para(body, "• " + text, 20, INK, first=first, space_after=10)
        first = False
    s.notes_slide.notes_text_frame.text = notes
    return s


def add_closing_slide(title, bullets, notes):
    s = prs.slides.add_slide(BLANK)
    _bg(s, DARK)
    bar = s.shapes.add_shape(1, Inches(0), Inches(0), Inches(13.333), Inches(0.16))
    bar.fill.solid()
    bar.fill.fore_color.rgb = ACCENT
    bar.line.fill.background()
    tf = _box(s, 0.9, 0.7, 11.5, 1.2)
    _para(tf, title, 34, WHITE, bold=True, first=True)
    body = _box(s, 0.9, 2.0, 11.5, 4.5)
    first = True
    for b in bullets:
        _para(body, "• " + b, 20, RGBColor(0xD8, 0xD8, 0xE0), first=first,
              space_after=12)
        first = False
    s.notes_slide.notes_text_frame.text = notes
    return s


# ---------------------------------------------------------------- slides ----

add_title_slide(
    "Exploring Claude Plugins\nfor Developer Productivity",
    "What they are, how to build one, and a live demo",
    "0:00–0:05 (5 min). Welcome. One-line intro: today we look at Claude Code "
    "plugins — what they package, how teams install them, and three live demos "
    "on a real repo. Set expectations: 20 min talk, 30 min demo, 20 min lab.",
)

add_content_slide(
    "Roadmap",
    [
        "5 min   Opening",
        "20 min  Presentation (this deck)",
        "30 min  Live demo — review, debug, release notes",
        "20 min  Hands-on lab — install and use a real plugin",
        "15 min  Best practices, Q&A, wrap-up",
    ],
    "0:05–0:07. Walk the agenda quickly. Emphasize the lab: everyone "
    "installs a real plugin themselves. Mention backups: runbook + cheat sheet "
    "in the kit if anything fails live.",
    kicker="Agenda",
)

add_content_slide(
    "Why plugins? Three daily pains",
    [
        ("head", "1. The same instructions, typed every time"),
        ("sub", "Review checklists, commit conventions, release-note formats — "
               "re-explained in every session."),
        ("head", "2. Knowledge lives in one person's head"),
        ("sub", "The reviewer who 'just knows' the rules can't scale to the team."),
        ("head", "3. Setup doesn't travel"),
        ("sub", "Hooks, MCP servers, and subagents configured on one laptop "
               "don't reach the rest of the team."),
    ],
    "0:07–0:10. Ask the room: which of these three pains hurts most? "
    "Keep it conversational — this is the hook for the whole session.",
    kicker="The problem",
)

add_content_slide(
    "What a plugin is",
    [
        "A directory that packages components Claude Code loads as one unit",
        "Components: skills, agents (subagents), hooks, MCP servers, and more",
        "A manifest (.claude-plugin/plugin.json) names and describes it",
        "Plugin parts are namespaced: /team-dev-toolkit:review",
        "Install once from a marketplace; updates and sharing come free",
    ],
    "0:10–0:13. Contrast with standalone pieces: skills, hooks, and MCP "
    "servers all work on their own — a plugin is how you ship the bundle. "
    "Facts verified in docs/SOURCES.md.",
    kicker="The unit of reuse",
)

add_content_slide(
    "Anatomy of a plugin",
    [
        ("code", "my-plugin/"),
        ("code", "├── .claude-plugin/plugin.json   # manifest (name required)"),
        ("code", "├── skills/<name>/SKILL.md       # invocable as /plugin:skill"),
        ("code", "├── agents/<name>.md             # subagent definition"),
        ("code", "├── hooks/hooks.json             # lifecycle hooks"),
        ("code", "├── scripts/                     # files hooks can call"),
        ("code", "└── .mcp.json                    # MCP servers (optional)"),
    ],
    "0:13–0:15. This is the real tree from the kit's team-dev-toolkit. Only "
    "plugin.json lives inside .claude-plugin/ — components sit next to it. "
    "Mention claude plugin validate checks this layout.",
    kicker="Under the hood",
)

add_content_slide(
    "Marketplaces and installing",
    [
        "A marketplace is a catalog: .claude-plugin/marketplace.json lists plugins",
        ("code", "/plugin marketplace add ./plugin-marketplace"),
        ("code", "/plugin install team-dev-toolkit@team-dev-marketplace"),
        "Or from the shell: claude plugin install <name>@<marketplace>",
        "Choose a scope: you (user), this repo (project), or this machine only (local)",
        "Anthropic's official marketplace (claude-plugins-official) is added automatically",
    ],
    "0:15–0:17. Local path installs need no network — that's why the demo "
    "uses one. Official marketplace names are reserved; everything else is "
    "third-party and worth a look before installing.",
    kicker="How plugins reach you",
)

add_content_slide(
    "Plugin, or a standalone piece?",
    [
        ("head", "Use a standalone skill/hook/MCP when…"),
        ("sub", "It serves one project or only you"),
        ("sub", "You are still experimenting with the idea"),
        ("head", "Make it a plugin when…"),
        ("sub", "Several pieces should ship and version together"),
        ("sub", "Teammates or many projects need the same setup"),
        ("sub", "You want marketplace updates instead of copy-paste"),
    ],
    "0:17–0:18. Quick decision rule. Reinforce: nothing is lost by starting "
    "standalone — components move into a plugin folder later, they just gain "
    "a name prefix.",
    kicker="A decision rule",
)

add_content_slide(
    "Fitting plugins into the dev loop",
    [
        "Review: a skill that checks diffs against CLAUDE.md conventions",
        "Debug: a skill that reproduces a failing test and finds root cause",
        "Release notes: a skill that summarizes merged PRs",
        "Hooks: run the formatter automatically after every edit",
        "MCP: give Claude live access to your issue tracker or database",
        "The loop: write code → plugin checks it → you review → ship",
    ],
    "0:18–0:20. Each bullet maps to something in the demo. Emphasize that "
    "hooks fire on lifecycle events whether or not you invoke a skill — that "
    "is the always-on part of a plugin.",
    kicker="Where they help",
)

add_content_slide(
    "Practical use cases",
    [
        "commit-commands (official): /commit, /commit-push-pr, /clean_gone",
        "Team review skills encoding your CLAUDE.md rules",
        "Release-notes generators from git history",
        "Debug assistants that start from the failing test",
        "Onboarding: new hires get the team's whole setup in one install",
        "Org rollouts: admins can require plugins via managed settings",
    ],
    "0:20–0:21. commit-commands is real — the lab uses it. The onboarding "
    "point lands well: the setup travels with the repo.",
    kicker="Seen in the wild",
)

add_content_slide(
    "Security and trust",
    [
        "A plugin can run code on your machine with your user privileges",
        "Hooks, monitors, and MCP/LSP servers run outside the sandbox",
        "Skills and agents are instructions — they steer what Claude does",
        "Before installing: read hooks/hooks.json, .mcp.json, and bin/",
        "Check the marketplace source: claude plugin marketplace list",
        "Official names (claude-plugins-official) are Anthropic's; others are third-party",
    ],
    "0:21–0:23. Honest tone: plugins are powerful, review before installing. "
    "The /plugin details pane shows a Will-install summary. Mention uninstall "
    "and the 14-day cache cleanup if trust is lost.",
    kicker="Trust but verify",
)

add_content_slide(
    "Best practices",
    [
        "Start small: one skill, one job, then grow the plugin",
        "Write skills against CLAUDE.md so reviews stay consistent",
        "Keep secrets out: use placeholders and userConfig for tokens",
        "Validate before sharing: claude plugin validate --strict",
        "Install at the narrowest scope that works (local < project < user)",
        "Measure cost: claude plugin details shows per-component tokens",
    ],
    "0:23–0:24. These habits make plugins maintainable. userConfig with "
    "sensitive:true is how plugins ask for tokens safely — in the docs if asked.",
    kicker="Habits that scale",
)

add_closing_slide(
    "Next steps — and the demo",
    [
        "In the lab you will install a real plugin yourself",
        "Demo 1: review a branch with a planted bug",
        "Demo 2: debug a failing test with the debug skill",
        "Demo 3: release notes from merged PR-style history",
        "Kit: repo/orders-demo + plugin-marketplace + runbook",
        "Commands you need: /plugin, claude plugin install",
    ],
    "0:24–0:25 talk end; demo starts at the 25-minute mark. Hand off to "
    "terminal: repo/orders-demo on feature/discounts with team-dev-toolkit "
    "installed. If anything fails, use the runbook recovery table.",
)

prs.save(OUT)
print(f"wrote {OUT} ({len(prs.slides.__iter__.__self__._sldIdLst)} slides)")
