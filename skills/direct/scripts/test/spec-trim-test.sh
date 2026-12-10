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
  local f=$1 status=$2 trim=$3 n=$4 i
  { printf '# X\n\nStatus: %s\nBranch: b\nBase: origin/main\nDate: 2026-12-10\n' "$status"
    [ -z "$trim" ] || printf 'Trim: %s\n' "$trim"
    printf '\n## Problem\n\np\n\n## User stories\n\n### US-1 One\n\nAs the owner, I want x.\n\n'
    for i in $(seq 1 "$n"); do printf -- '- US-1.AC%s: Given x, when y, then z.\n' "$i"; done
    printf '\n## Decisions\n\n- d\n\n## Out of Scope\n\n- y\n\n## Manual check\n\n1. z\n'; } > "$f"
}

missing='criteria in a draft spec and no "Trim:" line. Fix: add "Trim: pending" under the Date line, then run the trim check (/spec step 4) before the spec is approved.'
pending='Trim is pending in an approved spec. Fix: run the trim check (/spec step 4), put its cuts to the owner, and write "Trim: <taken> of <proposed> cuts taken" or "Trim: none proposed"; in a spec of 6 criteria or fewer, delete the line.'

spec "$d/a.md" draft "" 7
line=$(grep -n '^- US-1.AC7:' "$d/a.md" | cut -d: -f1)
expect "draft, 7 criteria, no Trim line" 1 "$d/a.md:$line: 7 $missing" check-spec "$d/a.md"

while IFS='|' read -r name status trim n; do
  spec "$d/b.md" "$status" "$trim" "$n"
  expect "$name" 0 "" check-spec "$d/b.md"
done <<'ROWS'
draft, 6 criteria, no Trim line|draft||6
draft, 7 criteria, Trim pending|draft|pending|7
draft, 7 criteria, Trim recorded|draft|2 of 3 cuts taken|7
approved, 7 criteria, no Trim line|approved||7
approved, 7 criteria, Trim recorded|approved|none proposed|7
ROWS

spec "$d/c.md" approved pending 7
line=$(grep -n '^Trim:' "$d/c.md" | cut -d: -f1)
expect "approved, Trim pending" 1 "$d/c.md:$line: $pending" check-spec "$d/c.md"

[ $fail = 0 ] && echo "OK spec-trim-test"
exit $fail
