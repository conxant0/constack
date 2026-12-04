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

review US-1.AC1=yes US-1.AC2=no
index '- F05: US-1.AC3; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC3'
check "US-1.AC2: no fix line lists the criterion" 0 ""
index '- F07: US-1.AC2; files: a.tsx; fixes: pull request comment on a.tsx:12 about US-1.AC2'
check "US-1.AC2: the only fix line cites a pull request comment" 0 ""
index '- F08: US-1.AC21; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC21'
check "US-1.AC2: the only fix line is for US-1.AC21" 0 ""
index '- F04: US-1.AC2, US-1.AC3; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC3'
check "US-1.AC2: a fix line lists two criteria but cites only the other's row" 0 ""
index "$F03" '- 2026-12-04, US-1.AC2 (fable): repeat, chose: manual check; step: 2; why: the test cannot see the colour'
review US-1.AC1=yes US-1.AC2=yes US-1.AC6=yes
check "US-1.AC2: the review grades no criterion no" 0 ""

TIGHTEN='- 2026-12-04, US-1.AC2 (fable): repeat, chose: tighten; step: Manual check 2 covers the colour; why: a builder could drop the border by accident'
index "$F03" "$TIGHTEN"; review US-1.AC1=yes US-1.AC2=no
check "US-1.AC3: a tighten decision and one fix line" 0 ""

USED='Fix: the one extra tightening is used; write no fix line, and the decision agent moves what the test cannot see to the Manual check and Out of Scope.'
index "$F03
- F09: US-1.AC2; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC2" "$TIGHTEN"
check "US-1.AC4: a tighten decision and a second fix line" 1 "FAIL repeat US-1.AC2: graded no again after fix line F09. $USED"

OWNER='Fix: it failed again after it was moved to the Manual check; write no fix line, and ask the owner.'
MANUAL='- 2026-12-05, US-1.AC2 (fable): repeat, chose: manual check; step: 2; why: the test cannot see the border; spec commit abc1234'
index "$F03" "$MANUAL"
check "US-1.AC5: graded no after a manual check decision" 1 "FAIL repeat US-1.AC2: graded no again after the manual check decision and fix line F03. $OWNER"
index "$F03
- F09: US-1.AC2; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC2" "$TIGHTEN
$MANUAL"
check "US-1.AC5: a manual check decision after a tighten decision" 1 "FAIL repeat US-1.AC2: graded no again after the manual check decision and fix line F09. $OWNER"

PASS="Fix: pass the feature's index and its review: repeat-check docs/work/<feature>/index.md docs/work/<feature>/review.md."
index "$F03"; review US-1.AC2=no
expect "US-1.AC6: no arguments" 2 "FAIL repeat-check: no index and review given. $PASS"
expect "US-1.AC6: an index that cannot be read" 2 "FAIL repeat-check: cannot read $d/gone.md. $PASS" "$d/gone.md" "$REV"
expect "US-1.AC6: a review that cannot be read" 2 "FAIL repeat-check: cannot read $d/gone.md. $PASS" "$IDX" "$d/gone.md"
printf '# X: build index\n\n## Rulings\n%s\n' "$F03" > "$IDX"
check "US-1.AC6: an index with no Parts section" 2 "FAIL repeat-check: $IDX has no ## Parts section. $PASS"
review US-1.AC2=yes
check "US-1.AC6: an index with no Parts section and no criterion graded no" 2 "FAIL repeat-check: $IDX has no ## Parts section. $PASS"

[ $fail = 0 ] && echo "OK repeat-check-test"
exit $fail
