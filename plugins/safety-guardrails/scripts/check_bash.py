#!/usr/bin/env python3
"""PreToolUse hook for Bash: block a few risky commands.

Exit code 2 blocks the tool call, and stderr is shown to Claude as the reason.
"""
import json
import re
import sys

RULES = [
    (r"\brm\s+-[a-z]*r[a-z]*f[a-z]*\s+(/|~|\$HOME)(\s|$)", "Recursive delete of / or the home folder is blocked."),
    (r"\bgit\s+push\b.*(--force|-f\b)(?!-with-lease).*\b(main|master)\b", "Force-pushing to main/master is blocked. Use a branch and a PR."),
    (r"\bgit\s+push\b.*\b(main|master)\b.*(--force|-f\b)(?!-with-lease)", "Force-pushing to main/master is blocked. Use a branch and a PR."),
    (r"\bgit\s+reset\s+--hard\s+origin", "git reset --hard to a remote discards local work. Ask the user first."),
    (r"\b(curl|wget)\b[^|]*\|\s*(sudo\s+)?(ba|z)?sh\b", "Piping a download straight into a shell is blocked."),
]

def main() -> int:
    data = json.load(sys.stdin)
    command = data.get("tool_input", {}).get("command", "")
    for pattern, reason in RULES:
        if re.search(pattern, command):
            print(f"safety-guardrails: {reason}", file=sys.stderr)
            return 2
    return 0

if __name__ == "__main__":
    sys.exit(main())
