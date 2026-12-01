#!/usr/bin/env bash
# Checks the names other tools and readers depend on (commands, placeholders, headings), not the prose around them.
set -u
root=$(cd "$(dirname "$0")/../../../.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

has() { # has <ac> <file> <token> <why>
  grep -qF -- "$3" "$R/$2" 2>/dev/null && return 0
  echo "FAIL $1: $2 never names $3 ($4). Fix: name $3 in $2 where it applies, or update this test if $3 was renamed on purpose."
}

R=$d; echo "old words" > "$d/a.md"
got=$(has US-0.AC1 a.md '`new`' "a self-test")
want='FAIL US-0.AC1: a.md never names `new` (a self-test). Fix: name `new` in a.md where it applies, or update this test if `new` was renamed on purpose.'
[ "$got" = "$want" ] || { printf 'FAIL self-test: got:\n%s\nwant:\n%s\n' "$got" "$want"; fail=1; }
[ -z "$(has US-0.AC1 a.md 'old' "a self-test")" ] || { echo "FAIL self-test: has flagged a token that is there"; fail=1; }
R=$root

res=$(
  has US-3.AC2 skills/unblock/SKILL.md '`wf ruling`' "where a settled part's ruling is logged"
  has US-3.AC2 skills/unblock/SKILL.md '`wf set`' "how a settled part goes back to todo"
  has US-3.AC2 skills/unblock/SKILL.md 'scripts/afk-loop' "the restart command in the hand-off"
  has US-3.AC3 skills/direct/references/helper.md '<RULINGS>' "the placeholder /direct fills with the part's Rulings lines"
  has US-4.AC1 skills/direct/SKILL.md '(fable)' "the tag the hand-off lists rulings by"
  has US-4.AC1 skills/direct/SKILL.md 'Fable rulings: none' "the hand-off line for no rulings"
  has US-4.AC1 skills/direct/SKILL.md 'Escalations: none' "the hand-off line for no escalations"
  has US-5.AC1 skills/final-review/assets/review-template.md '## Fix lines' "the heading wf check-review reads"
)
[ -z "$res" ] || { printf '%s\n' "$res"; fail=1; }
[ $fail = 1 ] || echo "OK one-lane-docs-test"
exit $fail
