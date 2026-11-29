#!/usr/bin/env bash
# preflight.sh — verify the machine and repo are ready for the session.
#
# Checks: Node, npm, git, Claude Code CLI, network to the docs site,
# the demo repo's four branches, and the expected test state per branch
# (fails on feature/discounts, passes on main and solution/discounts).
#
# Usage:
#   scripts/preflight.sh           run all checks, print PASS/FAIL summary
#   scripts/preflight.sh --help    show this text
#
# Exit code: 0 if everything passes, 1 otherwise.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO="$KIT_ROOT/repo/orders-demo"

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

PASS=0
FAIL=0
RESULTS=()

ok()   { PASS=$((PASS+1)); RESULTS+=("PASS  $1"); }
bad()  { FAIL=$((FAIL+1)); RESULTS+=("FAIL  $1"); }
info() { RESULTS+=("      $1"); }

echo "== Claude Plugins Demo Kit — preflight =="
echo

# --- tools ---------------------------------------------------------------

check_tool() { # check_tool <name> <min-version-or-empty> <fix-hint>
  local name="$1" hint="$2"
  if command -v "$name" >/dev/null 2>&1; then
    ok "$name: $(command -v "$name")"
  else
    bad "$name not found — $hint"
  fi
}

check_tool node "install Node.js 18+ (https://nodejs.org)"
check_tool npm  "install Node.js (npm ships with it)"
check_tool git  "install git (https://git-scm.com)"
check_tool claude "install Claude Code: https://code.claude.com/docs/en/quickstart"

if command -v node >/dev/null 2>&1; then
  info "node $(node --version), npm $(npm --version 2>/dev/null || echo '?')"
fi
if command -v claude >/dev/null 2>&1; then
  info "claude $(claude --version 2>/dev/null | head -1)"
fi

# --- network -------------------------------------------------------------

if command -v curl >/dev/null 2>&1; then
  if curl -fsSI --max-time 8 https://code.claude.com/docs/en/plugins >/dev/null 2>&1; then
    ok "network: code.claude.com reachable"
  else
    bad "network: cannot reach code.claude.com — needed for the lab's official plugin"
  fi
else
  info "curl not found — skipping network check"
fi

# --- demo repo ------------------------------------------------------------

if [ ! -d "$REPO/.git" ]; then
  bad "demo repo missing at $REPO — run scripts/build-repo.sh"
else
  ok "demo repo exists"

  missing=""
  for b in main feature/discounts solution/discounts history/release; do
    git -C "$REPO" rev-parse --verify --quiet "refs/heads/$b" >/dev/null \
      || missing="$missing $b"
  done
  if [ -z "$missing" ]; then
    ok "all four branches present"
  else
    bad "missing branches:$missing — run scripts/build-repo.sh"
  fi

  # dependencies
  if [ ! -d "$REPO/node_modules" ]; then
    info "node_modules missing — running npm install in repo/orders-demo"
    (cd "$REPO" && npm install --no-audit --no-fund >/dev/null 2>&1) \
      && ok "npm install completed" \
      || bad "npm install failed in repo/orders-demo"
  else
    ok "node_modules present"
  fi

  # test state per branch (only if node_modules usable)
  if [ -d "$REPO/node_modules" ]; then
    ORIG_BRANCH="$(git -C "$REPO" rev-parse --abbrev-ref HEAD)"
    restore() { git -C "$REPO" checkout -q "$ORIG_BRANCH" 2>/dev/null || true; }
    trap restore EXIT

    for spec in "main:pass" "solution/discounts:pass" "feature/discounts:fail"; do
      branch="${spec%%:*}"
      want="${spec##*:}"
      git -C "$REPO" checkout -q "$branch" 2>/dev/null || { bad "cannot checkout $branch"; continue; }
      out="$(cd "$REPO" && npm test 2>&1)"
      if echo "$out" | grep -q "failed"; then
        got="fail"
      else
        got="pass"
      fi
      if [ "$got" = "$want" ]; then
        ok "tests on $branch: $got (expected)"
      else
        bad "tests on $branch: got $got, expected $want — run scripts/reset.sh"
      fi
    done
    restore
    trap - EXIT
  fi
fi

# --- plugin ---------------------------------------------------------------

if command -v claude >/dev/null 2>&1; then
  if claude plugin list 2>/dev/null | grep -q "team-dev-toolkit"; then
    ok "team-dev-toolkit plugin installed"
  else
    bad "team-dev-toolkit not installed — run: claude plugin marketplace add ./plugin-marketplace && claude plugin install team-dev-toolkit@team-dev-marketplace"
  fi
fi

# --- summary ---------------------------------------------------------------

echo
for r in "${RESULTS[@]}"; do echo "  $r"; done
echo
echo "Summary: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
