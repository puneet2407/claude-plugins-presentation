#!/usr/bin/env bash
# reset.sh — restore the demo repo to its starting state.
#
# Starting state = repo/orders-demo exists, is on `main`, has a clean
# working tree, all four branches present, dependencies installed.
# If the repo is missing entirely, it is rebuilt via build-repo.sh.
#
# Usage:
#   scripts/reset.sh           reset the demo repo
#   scripts/reset.sh --help    show this text

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO="$KIT_ROOT/repo/orders-demo"

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

if [ ! -d "$REPO/.git" ]; then
  echo "repo/orders-demo not found — building it first"
  FORCE=0 "$SCRIPT_DIR/build-repo.sh"
fi

cd "$REPO"

# Drop any in-progress merge/rebase state, then hard-reset main and clean
git merge --abort 2>/dev/null || true
git rebase --abort 2>/dev/null || true
git checkout -q main
git reset -q --hard
git clean -q -fd   # keeps gitignored paths like node_modules

# Make sure dependencies are installed for the checked-out tree
if [ ! -d node_modules ] || [ ! -d node_modules/vitest ]; then
  echo "installing dependencies"
  npm install --no-audit --no-fund
fi

echo "Reset complete. Branches:"
git branch --list
echo "On branch: $(git rev-parse --abbrev-ref HEAD)"
echo "Working tree: $(git status --porcelain | wc -l | tr -d ' ') changed files"
