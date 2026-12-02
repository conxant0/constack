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

# spec <file> <status> <AC id suffix>...: one story whose criteria carry the given ids
# (a suffix ending in "-" is written as a removed criterion)
spec() {
  local f=$1 status=$2 id; shift 2
  { printf '# X\n\nStatus: %s\nBranch: b\nBase: origin/main\nDate: 2026-12-02\n\n## Problem\n\np\n\n## User stories\n\n### US-1 One\n\nAs the owner, I want x.\n\n' "$status"
    for id in "$@"; do
      case $id in
        *-) printf -- '- US-1.AC%s: removed (the owner, 2026-12-02: not needed).\n' "${id%-}" ;;
        *) printf -- '- US-1.AC%s: Given x, when y, then z.\n' "$id" ;;
      esac
    done
    printf '\n## Decisions\n\n- d\n\n## Out of Scope\n\n- y\n\n## Manual check\n\n1. z\n'; } > "$f"
}

split='criteria in a draft spec, limit 15. Fix: split the spec into smaller specs, each built as its own pull request.'

# US-1.AC1: a draft with 16 criteria is refused on the 16th criterion's line; a lettered one counts
while IFS='|' read -r name ids; do
  # shellcheck disable=SC2086
  spec "$d/a.md" draft $ids
  line=$(grep -n '^- US-1.AC' "$d/a.md" | sed -n 16p | cut -d: -f1)
  expect "US-1.AC1 $name" 1 "$d/a.md:$line: 16 $split" check-spec "$d/a.md"
done <<'ROWS'
16 plain criteria|1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16
15 plain and one lettered|1 2 3 4 5 6 7 8 9 10 11 12 13 14 14b 15
ROWS

# US-1.AC2: a draft with 15 criteria passes; a removed criterion is not counted
while IFS='|' read -r name ids; do
  # shellcheck disable=SC2086
  spec "$d/b.md" draft $ids
  expect "US-1.AC2 $name" 0 "" check-spec "$d/b.md"
done <<'ROWS'
15 plain criteria|1 2 3 4 5 6 7 8 9 10 11 12 13 14 15
15 plain and one removed|1 2 3 4 5 6 7 8- 9 10 11 12 13 14 15 16
ROWS

# US-1.AC3: an approved spec with 16 criteria passes
spec "$d/c.md" approved 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16
expect "US-1.AC3 approved with 16 criteria" 0 "" check-spec "$d/c.md"

[ $fail = 0 ] && echo "OK spec-size-test"
exit $fail
