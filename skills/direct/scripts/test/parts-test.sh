#!/usr/bin/env bash
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
plan() {
  local p=$d/$1 n=$2 i; shift 2; mkdir -p "$p"
  { printf '# X\n\nStatus: approved\n\n### US-1 x\n\n'; for ((i = 1; i <= n; i++)); do printf -- '- US-1.AC%d: Given a, when b, then c.\n' $i; done; } > "$p/spec.md"
  { printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: b\nBase: origin/main\nTest command: `true`\n\n'
    printf '| Part | Title | Blocked by | Status |\n|---|---|---|---|\n'
    while [ "$1" != -- ]; do printf '%s\n' "$1"; shift; done; shift
    printf '\n## Parts\n\n'; printf '%s\n' "$@"; printf '\n## Rulings\n'; } > "$p/index.md"
}
expect() {
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$wf" "$@" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}

plan miss 3 '| P1 | a | none | todo |' '| P2 | b | P1 | todo |' -- '- P1: US-1.AC1; files: a.sh' '- P2: US-1.AC3; files: b.sh'
expect "AC in no part" 1 "$d/miss/spec.md:8: US-1.AC2 is in no part. Fix: add it to a part under \"## Parts\" in $d/miss/index.md." parts "$d/miss/index.md"
plan ok 3 '| P1 | a | none | todo |' '| P2 | b | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- P2: US-1.AC3; files: b.sh, a.sh'
expect "every AC in one part" 0 "" parts "$d/ok/index.md"
plan rows 1 '| P1 | a | none | todo |' '| P2 | b | P1 | todo |' -- '- P1: US-1.AC1; files: a.sh' '- P3: none; files: c.sh'
expect "row and line mismatch" 1 "$d/rows/index.md:11: P2 has a row but no line under \"## Parts\". Fix: add \"- P2: <AC ids>; files: <paths it owns>\", or delete its row.
$d/rows/index.md:16: P3 has a line under \"## Parts\" but no row. Fix: add its row to the table, or delete the line." parts "$d/rows/index.md"

plan dup 2 '| P1 | a | none | todo |' '| P2 | b | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- P2: US-1.AC1; files: b.sh'
expect "AC under two open parts" 1 "$d/dup/index.md:16: US-1.AC1 is listed under P1 and P2. Fix: leave it in one of them." parts "$d/dup/index.md"

plan share 3 '| P1 | a | none | todo |' '| P2 | b | none | todo |' '| P3 | c | P2 | todo |' -- '- P1: US-1.AC1; files: src/a.py, tests/test_a.py' '- P2: US-1.AC2; files: `src/b.py`, src/a.py' '- P3: US-1.AC3; files: src/c.py'
expect "shared file, no path" 1 "$d/share/index.md:17: P1 and P2 both list src/a.py, and neither is blocked by the other. Fix: give the file to one part, or order the two (one blocked by the other)." parts "$d/share/index.md"
plan chain 3 '| P1 | a | none | todo |' '| P2 | b | P1 | todo |' '| P3 | c | P2 | todo |' -- '- P1: US-1.AC1; files: src/a.py' '- P2: US-1.AC2; files: src/b.py' '- P3: US-1.AC3; files: src/a.py'
expect "shared file on a blocked-by path" 0 "" parts "$d/chain/index.md"
dirmsg() { echo "$1:$2: $3 lists $4 and $5 lists $6, which is inside it, and neither is blocked by the other. Fix: give the folder to one part, or order the two (one blocked by the other)."; }
plan dirf 2 '| P1 | a | none | todo |' '| P2 | b | none | todo |' -- '- P1: US-1.AC1; files: a/' '- P2: US-1.AC2; files: a/foo.py'
expect "folder then a file inside it, unblocked" 1 "$(dirmsg "$d/dirf/index.md" 16 P1 a/ P2 a/foo.py)" parts "$d/dirf/index.md"
plan fdir 2 '| P1 | a | none | todo |' '| P2 | b | none | todo |' -- '- P1: US-1.AC1; files: a/sub/x.py' '- P2: US-1.AC2; files: `a/`'
expect "file then the folder holding it, unblocked" 1 "$(dirmsg "$d/fdir/index.md" 16 P2 a/ P1 a/sub/x.py)" parts "$d/fdir/index.md"
plan dblk 2 '| P1 | a | none | todo |' '| P2 | b | P1 | todo |' -- '- P1: US-1.AC1; files: a/' '- P2: US-1.AC2; files: a/foo.py'
expect "folder and a file inside it, one blocked by the other" 0 "" parts "$d/dblk/index.md"
plan dnear 2 '| P1 | a | none | todo |' '| P2 | b | none | todo |' -- '- P1: US-1.AC1; files: a/' '- P2: US-1.AC2; files: ab/foo.py, a'
expect "folder and a path that only starts with its name" 0 "" parts "$d/dnear/index.md"

plan next 2 '| P1 | a | none | done abc12345 |' '| P2 | b | P1 | todo |' -- '- P1: US-1.AC1; files: a.sh' '- P2: US-1.AC2; files: b.sh'
expect "frontier on parts" 0 "P2" frontier "$d/next/index.md"
[ $fail = 0 ] && echo "OK parts-test"; exit $fail
