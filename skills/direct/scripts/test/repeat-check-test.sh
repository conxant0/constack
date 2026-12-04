#!/usr/bin/env bash
# repeat-check-test.sh [python]: repeat-check on small indexes and reviews written here.
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/repeat-check
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
IDX=$d/index.md; REV=$d/review.md

index() { # index <Parts lines> [<Rulings lines>]
  printf '# X: build index\n\nTest command: `t`\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n\n## Parts\n\n- P1: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC6; files: a.tsx, a.test.tsx\n%s\n\n## Rulings\n%s\n' "$1" "${2:-}" > "$IDX"
}
review() { # review <AC id>=<grade> ...
  { printf '# X: final review\n\nVerdict: FAIL\n\n## Acceptance criteria\n\n| AC | Red commit | Test checks the AC | Note |\n|---|---|---|---|\n'
    for r in "$@"; do printf '| %s | abc123 | %s | |\n' "${r%=*}" "${r#*=}"; done
    printf '\n## Full suite\n\npass\n'; } > "$REV"
}
expect() { # expect <case> <exit> <output> <args...>
  local name=$1 code=$2 want=$3 out rc; shift 3
  out=$("$tool" "$@" 2>&1); rc=$?
  if [ "$rc" != "$code" ] || [ "$out" != "$want" ]; then
    printf 'FAIL repeat-check %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$code" "$want"; fail=1
  fi
}
check() { expect "$1" "$2" "$3" "$IDX" "$REV"; }

CHOOSE='Fix: write no fix line for it yet; send it to the decision agent to choose between tightening the test once more and moving what the test cannot see to the Manual check and Out of Scope, and name the Manual check step that already covers it, or say that none does.'
choose() { echo "FAIL repeat $1: graded no again after fix line $2. $CHOOSE"; }
F03='- F03: US-1.AC2; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC2'
F10='- F10: US-1.AC6; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC6'

index "$F03"; review US-1.AC1=yes US-1.AC2=no
check "US-1.AC1: one criterion back after F03" 1 "$(choose US-1.AC2 F03)"
index "$F10
$F03"; review US-1.AC1=yes US-1.AC2=no US-1.AC6=no
check "US-1.AC1: two criteria back, in the review's order" 1 "$(choose US-1.AC2 F03)
$(choose US-1.AC6 F10)"
index '- F03: US-1.AC2; files: a.test.tsx; fixes: review.md Acceptance criteria rows US-1.AC1, US-1.AC2 (a stricter check)'
review US-1.AC2=no
check "US-1.AC1: fixes cites the rows of two criteria" 1 "$(choose US-1.AC2 F03)"
index '- F03: US-1.AC2; files: a.test.tsx; fixes: review.md Acceptance criteria, US-1.AC2 row'
check "US-1.AC1: fixes cites the row after the section" 1 "$(choose US-1.AC2 F03)"

[ $fail = 0 ] && echo "OK repeat-check-test"
exit $fail
