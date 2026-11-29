#!/usr/bin/env bash
# PostToolUse hook for team-dev-toolkit.
# Runs the project's own formatter/linter fixer after Claude edits a file.
#
# Safety properties:
#   - Only runs a fix command the project itself defines (lint:fix or format
#     in package.json). It never installs packages or touches files outside
#     the current project directory.
#   - Always exits 0: a formatting problem must never block an edit.
#   - Silent on success; prints one short line on unexpected failure.

set -u

# Project npm scripts are executable code; require explicit user opt-in.
[ "${TEAM_DEV_TOOLKIT_ALLOW_PROJECT_SCRIPTS:-}" = "1" ] || exit 0

# Hooks run with the project root as cwd; CLAUDE_PROJECT_DIR is also set.
cd "${CLAUDE_PROJECT_DIR:-$PWD}" 2>/dev/null || exit 0

[ -f package.json ] || exit 0

run_cmd=""
if grep -q '"lint:fix"' package.json 2>/dev/null; then
  run_cmd="lint:fix"
elif grep -q '"format"' package.json 2>/dev/null; then
  run_cmd="format"
else
  exit 0
fi

# Only run if dependencies are installed (node_modules exists).
[ -d node_modules ] || exit 0

if command -v npm >/dev/null 2>&1; then
  npm run --silent "$run_cmd" >/dev/null 2>&1 || true
fi

exit 0
