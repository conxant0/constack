#!/usr/bin/env bash
# wf reads fix lines (F<nn> parts) in a /direct index: parts, scope and gate --final.
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
plan() { # plan <name> <n ACs> <table rows>... -- <part lines>...
  local p=$d/$1 n=$2 i; shift 2; mkdir -p "$p"
  { printf '# X\n\nStatus: approved\n\n### US-1 x\n\n'; for ((i = 1; i <= n; i++)); do printf -- '- US-1.AC%d: Given a, when b, then c.\n' $i; done; } > "$p/spec.md"
  { printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: b\nBase: origin/main\nTest command: `true`\n\n'
    printf '| Part | Title | Blocked by | Status |\n|---|---|---|---|\n'
    while [ "$1" != -- ]; do printf '%s\n' "$1"; shift; done; shift
    printf '\n## Open questions\n\nnone\n\n## Parts\n\n'; printf '%s\n' "$@"; printf '\n## Rulings\n'; } > "$p/index.md"
}
expect() {
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$wf" "$@" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}

# US-1.AC4: an AC may sit on several lines when at most one of them is not done
plan redo 2 '| P1 | a | none | done abc12345 |' '| F01 | fix | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- F01: US-1.AC2; files: b.sh'
expect "US-1.AC4 done part then todo fix line" 0 "" parts "$d/redo/index.md"
plan redo2 2 '| P1 | a | none | done abc12345 |' '| F01 | fix | P1 | todo |' -- '- F01: US-1.AC2; files: b.sh' '- P1: US-1.AC1, US-1.AC2; files: a.sh'
expect "US-1.AC4 todo fix line then done part" 0 "" parts "$d/redo2/index.md"
plan open 2 '| P1 | a | none | todo |' '| F01 | fix | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- F01: US-1.AC2; files: b.sh'
expect "US-1.AC4 part still todo" 1 "$d/open/index.md:20: US-1.AC2 is listed under P1 and F01. Fix: leave it in one of them." parts "$d/open/index.md"
plan doing 2 '| P1 | a | none | doing |' '| F01 | fix | P1 | todo |' -- '- F01: US-1.AC2; files: b.sh' '- P1: US-1.AC1, US-1.AC2; files: a.sh'
expect "US-1.AC4 part still doing" 1 "$d/doing/index.md:20: US-1.AC2 is listed under F01 and P1. Fix: leave it in one of them." parts "$d/doing/index.md"
plan twofix 2 '| P1 | a | none | done abc12345 |' '| F01 | fix | P1 | todo |' '| F02 | fix | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- F01: US-1.AC2; files: b.sh' '- F02: US-1.AC2; files: c.sh'
expect "US-1.AC4 two todo fix lines" 1 "$d/twofix/index.md:22: US-1.AC2 is listed under F01 and F02. Fix: leave it in one of them." parts "$d/twofix/index.md"

[ $fail = 0 ] && echo "OK fix-lines-wf-test"; exit $fail
