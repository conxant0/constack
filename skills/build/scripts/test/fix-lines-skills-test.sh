#!/usr/bin/env bash
set -u
root=$(cd "$(dirname "$0")/../../../.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
R=$root
checks=""

short() {
  local n
  n=$(sed -n 's/^description: //p' "$R/$2" 2>/dev/null | head -n 1 | tr -d '\n' | wc -c | tr -d ' ')
  [ "$n" -le "$3" ] || echo "FAIL $1: $2 description is $n characters, over $3. Fix: shorten the description in $2 to at most $3 characters."
}

R=$d/fx; mkdir -p "$R/skills"
printf -- '---\ndescription: %s\n---\n' "$(printf 'x%.0s' 1 2 3 4 5)" > "$R/skills/a.md"
want() { [ "$2" = "$3" ] || { printf 'FAIL self-test %s: got:\n%s\nwant:\n%s\n' "$1" "$2" "$3"; fail=1; }; }
want short "$(short US-0.AC4 skills/a.md 4)" \
  "FAIL US-0.AC4: skills/a.md description is 5 characters, over 4. Fix: shorten the description in skills/a.md to at most 4 characters."
want "short, within" "$(short US-0.AC4 skills/a.md 5)" ""
R=$root

FR=skills/final-review/SKILL.md
us1ac1() {
  short US-1.AC1 $FR 246
}
checks+=" us1ac1"

res=$(for c in $checks; do "$c"; done)
if [ -n "$res" ]; then printf '%s\n' "$res"; fail=1; fi
[ $fail = 1 ] || echo "OK fix-lines-skills-test:$checks"
exit $fail
