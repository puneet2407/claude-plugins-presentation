#!/usr/bin/env bash
# verify-all.sh — full kit verification.
#
# Runs: preflight checks, plugin validation, slide deck rebuild, and a
# deliverables checklist. Prints a final PASS/FAIL summary.
#
# Usage:
#   scripts/verify-all.sh           run everything
#   scripts/verify-all.sh --help    show this text

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
  sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

FAIL=0
step() { echo; echo "=== $1 ==="; }

step "Preflight (tools, network, repo state, plugin)"
"$SCRIPT_DIR/preflight.sh" || FAIL=1

step "Plugin validation"
if command -v claude >/dev/null 2>&1; then
  claude plugin validate "$KIT_ROOT/plugin-marketplace/team-dev-toolkit" \
    && claude plugin validate "$KIT_ROOT/plugin-marketplace" \
    || FAIL=1
else
  echo "claude CLI not found — skipping (mark plugin steps as unverified)"
fi

step "Slide deck rebuild"
if command -v python3 >/dev/null 2>&1; then
  (cd "$KIT_ROOT" && python3 slides/build-slides.py) || FAIL=1
else
  echo "python3 not found — skipping"
fi

step "Deliverables checklist"
required=(
  "README.md"
  "BUILD_REPORT.md"
  "docs/SOURCES.md"
  "docs/RUNBOOK.md"
  "docs/RECOVERY.md"
  "docs/LAB_WORKSHEET.md"
  "docs/LAB_WORKSHEET.pdf"
  "docs/LAB_ANSWER_KEY.md"
  "docs/QA.md"
  "docs/PREP_CHECKLIST.md"
  "docs/ATTENDEE_PREREQS.md"
  "docs/FEEDBACK_FORM.md"
  "docs/FOLLOWUP_EMAIL.md"
  "docs/RECORDING_GUIDE.md"
  "slides/claude-plugins-session.pptx"
  "slides/index.html"
  "slides/COMMAND_CHEAT_SHEET.pdf"
  "plugin-marketplace/.claude-plugin/marketplace.json"
  "plugin-marketplace/team-dev-toolkit/.claude-plugin/plugin.json"
  "scripts/build-repo.sh"
  "scripts/preflight.sh"
  "scripts/reset.sh"
  "scripts/verify-all.sh"
)
missing=0
for f in "${required[@]}"; do
  if [ -e "$KIT_ROOT/$f" ]; then
    echo "  ok    $f"
  else
    echo "  MISS  $f"
    missing=$((missing+1))
  fi
done
[ "$missing" -eq 0 ] || FAIL=1

echo
if [ "$FAIL" -eq 0 ]; then
  echo "verify-all: ALL CHECKS PASSED"
else
  echo "verify-all: FAILURES PRESENT — see above"
fi
exit "$FAIL"
