#!/usr/bin/env bash
set -u
here=$(cd "$(dirname "$0")" && pwd)
wf=$here/../wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

expect() {
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$wf" "$@" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}

spec() {
  local f=$1; shift
  { printf '# X\n\nStatus: approved\nBranch: b\nBase: origin/main\nDate: 2026-12-01\n\n## Problem\n\np\n\n## User stories\n\n### US-1 One\n\nAs the owner, I want x.\n\nmore\n\n'
    printf '%s\n' "$@"
    printf '\n## Decisions\n\n- d\n\n## Out of Scope\n\n- y\n\n## Manual check\n\n1. z\n'; } > "$f"
}

spec "$d/ac1.md" \
  "- US-1.AC1: Given x, when y, then z." \
  "- US-1.AC2: removed (the owner, 2026-12-01: no per-account list)." \
  "- US-1.AC3: Given x, when y, then z."
expect "US-1.AC1 a removed AC with its reason prints nothing" 0 "" check-spec "$d/ac1.md"

spec "$d/ac2.md" \
  "- US-1.AC1: Given x, when y, then z." \
  "- US-1.AC2: removed." \
  "- US-1.AC3: Given x, when y, then z."
line=$(grep -n -m1 '^- US-1.AC2' "$d/ac2.md" | cut -d: -f1)
expect "US-1.AC2 a removed AC with no reason is not Given / when / then" 1 "$d/ac2.md:$line: US-1.AC2 is not Given / when / then" check-spec "$d/ac2.md"

[ $fail = 0 ] && echo "OK removed-acs-test"
exit $fail
