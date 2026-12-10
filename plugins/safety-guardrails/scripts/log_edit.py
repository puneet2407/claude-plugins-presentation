#!/usr/bin/env python3
"""PostToolUse hook for Write/Edit: append each edited file to an audit log."""
import datetime
import json
import os
import sys

def main() -> int:
    data = json.load(sys.stdin)
    path = data.get("tool_input", {}).get("file_path", "")
    log_dir = os.environ.get("CLAUDE_PLUGIN_DATA") or os.path.expanduser("~/.claude")
    os.makedirs(log_dir, exist_ok=True)
    log_file = os.path.join(log_dir, "edits.log")
    stamp = datetime.datetime.now().isoformat(timespec="seconds")
    with open(log_file, "a", encoding="utf-8") as f:
        f.write(f"{stamp}\t{data.get('tool_name', '')}\t{path}\n")
    return 0

if __name__ == "__main__":
    sys.exit(main())
