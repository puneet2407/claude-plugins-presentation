#!/usr/bin/env python3
"""PreToolUse hook for Read/Write/Edit: keep Claude out of secret files."""
import json
import os
import sys

BLOCKED_NAMES = {".env", ".npmrc", ".pypirc", "id_rsa", "id_ed25519", "credentials.json"}
BLOCKED_SUFFIXES = (".pem", ".key", ".p12")

def main() -> int:
    data = json.load(sys.stdin)
    path = data.get("tool_input", {}).get("file_path", "")
    name = os.path.basename(path)
    allowed_templates = name.endswith((".example", ".sample", ".template"))
    if not allowed_templates and (
        name in BLOCKED_NAMES or name.startswith(".env.") or name.endswith(BLOCKED_SUFFIXES)
    ):
        print(
            f"safety-guardrails: {name} may contain secrets, so access is blocked. "
            "Ask the user to share only the values you need, or use a .env.example file.",
            file=sys.stderr,
        )
        return 2
    return 0

if __name__ == "__main__":
    sys.exit(main())
