#!/usr/bin/env bash
# fix-lines-skills-test.sh [python]: the skill texts tell /final-review, /resolve, /direct and /spec to
# write and build fix lines in the index. Prints OK or FAIL lines, exit 1 on any FAIL.
set -u
root=$(cd "$(dirname "$0")/../../../.." && pwd)
self=$(basename "$0")
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
R=$root
checks=""
# The deleted files' names, built from pieces so this file never refers to them.
t=test-only; old_prompt=$t-fix.md
t=fix-ticket; old_tpl=$t-template.md

lines() { # lines <file> <first ERE> [<end ERE>]: from the first matching line up to the end match, excluded
  [ -r "$R/$1" ] || return 0
  A=$2 B=${3:-} awk 'on && ENVIRON["B"] != "" && $0 ~ ENVIRON["B"] { exit } !on && $0 ~ ENVIRON["A"] { on = 1 } on' "$R/$1"
}
has() { # has <AC> <file> <where> <text>, reading the lines from stdin
  grep -qF -- "$4" && return 0
  echo "FAIL $1: $2 ($3) does not say: $4. Fix: add that instruction to $2 ($3), worded as $1 asks."
}
lacks() { # lacks <AC> <file> <what> <ERE>
  local hit
  hit=$(grep -nE -- "$4" "$R/$2" 2>/dev/null | head -n 1)
  [ -z "$hit" ] || echo "FAIL $1: $2:${hit%%:*} still names $3. Fix: reword that line so it no longer names $3; $1 replaces it."
}
gone() { # gone <AC> <path>: the file is deleted and nothing under skills, test, README.md or install.sh names it
  local name hits
  name=$(basename "$2")
  [ ! -e "$R/$2" ] || echo "FAIL $1: $2 still exists. Fix: git rm $2; $1 deletes it."
  hits=$(cd "$R" && grep -rlF --exclude="$self" -- "$name" skills test README.md install.sh 2>/dev/null | tr '\n' ' ')
  [ -z "$hits" ] || echo "FAIL $1: $name is still named in ${hits% }. Fix: remove each mention of $name; $1 deletes it."
}
short() { # short <AC> <file> <max>: the frontmatter description is at most <max> characters
  local n
  n=$(sed -n 's/^description: //p' "$R/$2" 2>/dev/null | head -n 1 | tr -d '\n' | wc -c | tr -d ' ')
  [ "$n" -le "$3" ] || echo "FAIL $1: $2 description is $n characters, over $3. Fix: shorten the description in $2 to at most $3 characters."
}

# Self-test: every check line ends with its Fix:.
R=$d/fx; mkdir -p "$R/skills" "$R/test"
printf -- '---\ndescription: %s\n---\n1. **One.** keep\nsays old words\n2. **Two.** next\n' "$(printf 'x%.0s' 1 2 3 4 5)" > "$R/skills/a.md"
echo gone > "$R/skills/old.md"; echo "see old.md" > "$R/test/b.md"
want() { [ "$2" = "$3" ] || { printf 'FAIL self-test %s: got:\n%s\nwant:\n%s\n' "$1" "$2" "$3"; fail=1; }; }
want has "$(lines skills/a.md '^1\. ' '^2\. ' | has US-0.AC1 skills/a.md "step 1" "new words")" \
  "FAIL US-0.AC1: skills/a.md (step 1) does not say: new words. Fix: add that instruction to skills/a.md (step 1), worded as US-0.AC1 asks."
want "has, inside the lines" "$(lines skills/a.md '^1\. ' '^2\. ' | has US-0.AC1 skills/a.md "step 1" "old words")" ""
want "has, outside the lines" "$(lines skills/a.md '^2\. ' '^3\. ' | has US-0.AC1 skills/a.md "step 1" "old words")" \
  "FAIL US-0.AC1: skills/a.md (step 1) does not say: old words. Fix: add that instruction to skills/a.md (step 1), worded as US-0.AC1 asks."
want lacks "$(lacks US-0.AC2 skills/a.md "the old words" 'old wor[d]s')" \
  "FAIL US-0.AC2: skills/a.md:5 still names the old words. Fix: reword that line so it no longer names the old words; US-0.AC2 replaces it."
want gone "$(gone US-0.AC3 skills/old.md)" "FAIL US-0.AC3: skills/old.md still exists. Fix: git rm skills/old.md; US-0.AC3 deletes it.
FAIL US-0.AC3: old.md is still named in test/b.md. Fix: remove each mention of old.md; US-0.AC3 deletes it."
want short "$(short US-0.AC4 skills/a.md 4)" \
  "FAIL US-0.AC4: skills/a.md description is 5 characters, over 4. Fix: shorten the description in skills/a.md to at most 4 characters."
want "short, within" "$(short US-0.AC4 skills/a.md 5)" ""
R=$root

FR=skills/final-review/SKILL.md
fr_fail() { lines $FR '^8\. \*\*On FAIL' '^9\. '; }
not_build='(^|[^.])/build([^/]|$)' # a route to /build, not the ../build/scripts folder
ticket_file="tickets/|ticket file|${old_tpl%.md}"

us1ac1() {
  fr_fail | has US-1.AC1 $FR "step 8" '| F<nn> | <title> | <blockers> | todo |'
  fr_fail | has US-1.AC1 $FR "step 8" '- F<nn>: <AC ids, or none (<removal|test isolation|refactor>)>; files: <paths>; fixes: <review.md section and line>'
  fr_fail | has US-1.AC1 $FR "step 8" "continues the index's highest F"
  fr_fail | has US-1.AC1 $FR "step 8" 'wf parts <index>'
  fr_fail | has US-1.AC1 $FR "step 8" 'apply every `Fix:` it prints before committing'
  lacks US-1.AC1 $FR "a ticket file or the fix ticket template" "$ticket_file"
  lacks US-1.AC1 $FR "a route to /build" "$not_build"
  lacks US-1.AC1 $FR "tickets in its gate" 'every ticket'
  short US-1.AC1 $FR 246
}
checks+=" us1ac1"

us1ac2() {
  fr_fail | has US-1.AC2 $FR "step 8" 'reword that AC in place in the spec'
  fr_fail | has US-1.AC2 $FR "step 8" 'its Given holds the exact values that fail'
  fr_fail | has US-1.AC2 $FR "step 8" '"Given a note written `Carried from abc123`"'
  fr_fail | has US-1.AC2 $FR "step 8" 'with no test code'
  fr_fail | has US-1.AC2 $FR "step 8" 'when a fix may edit a test that already exists'
  fr_fail | has US-1.AC2 $FR "step 8" '"F<nn> (final-review): <test file> may change: <what>"'
  fr_fail | has US-1.AC2 $FR "step 8" "in the index's Rulings"
}
checks+=" us1ac2"

us1ac3() {
  fr_fail | has US-1.AC3 $FR "step 8" '`/clear`, then `/direct <spec path>`, then `/final-review <spec path>`'
  lacks US-1.AC3 $FR "the test-only route" '[Tt]est-only'
  gone US-1.AC3 "skills/final-review/references/$old_prompt"
}
checks+=" us1ac3"

DI=skills/direct/SKILL.md
di_all() { lines $DI '^# /direct'; }
us2ac1() {
  di_all | has US-2.AC1 $DI "fix round" 'a todo row whose id starts with F'
  di_all | has US-2.AC1 $DI "fix round" 'skip the Open questions'
  di_all | has US-2.AC1 $DI "fix round" 'leave every done part alone'
  di_all | has US-2.AC1 $DI "fix round" 'count only the AC ids on todo lines'
  di_all | has US-2.AC1 $DI "fix round" 'build each todo line in index order'
  di_all | has US-2.AC1 $DI "fix round" 'mark it done with `WF done` before the next'
}
checks+=" us2ac1"

us2ac2() {
  di_all | has US-2.AC2 $DI "fix round" 'check-red-green.sh <worktree> <Base> "<Test command>" <index>:<line id> <start sha>'
  di_all | has US-2.AC2 $DI "fix round" 'with the feature'"'"'s Base as the base'
  di_all | has US-2.AC2 $DI "fix round" 'the commit saved right before it began that line'
  di_all | has US-2.AC2 $DI "fix round" 'the commit the helper was dispatched from'
  di_all | has US-2.AC2 $DI "fix round" 'fix a `FAIL` about its own commits (at most 2 tries)'
  di_all | has US-2.AC2 $DI "fix round" 'send a `FAIL` about a commit before the start to the decision agent'
}
checks+=" us2ac2"

RE=skills/resolve/SKILL.md
re_big() { lines $RE '^9\. \*\*Big items' '^10\. '; }
re_off() { lines $RE '^11\. \*\*Hand off' '^12\. '; }
us4ac1() {
  re_big | has US-4.AC1 $RE "step 9" 'edit or add the AC'
  re_big | has US-4.AC1 $RE "step 9" '`| F<nn> | <title> | <blockers> | todo |`'
  re_big | has US-4.AC1 $RE "step 9" '- F<nn>: <AC ids>; files: <paths>; fixes: <comment url> R# (decided by: reviewer|you)'
  re_big | has US-4.AC1 $RE "step 9" '"F<nn> (resolve): <test file> may change: <what>"'
  re_big | has US-4.AC1 $RE "step 9" 'when the fix may edit a test that already exists'
  re_big | has US-4.AC1 $RE "step 9" 'wf parts <index>` before and after'
  re_big | has US-4.AC1 $RE "step 9" 'a line that appears only after is yours to fix'
  re_off | has US-4.AC1 $RE "step 11" '`/clear`, then `/direct <spec path>`, then `/final-review <spec path>`'
  lacks US-4.AC1 $RE "a ticket file or the fix ticket template" "$ticket_file"
  lacks US-4.AC1 $RE "a route to /build" "$not_build"
  gone US-4.AC1 "skills/final-review/assets/$old_tpl"
}
checks+=" us4ac1"

SP=skills/spec/SKILL.md
sp_off() { lines $SP '^8\. \*\*Hand off' '^9\. '; }
us5ac2() {
  sp_off | has US-5.AC2 $SP "step 8" '`/clear`, then `/direct docs/work/<feature>/spec.md`'
  sp_off | has US-5.AC2 $SP "step 8" '`cd <worktree> && ~/.claude/skills/build/scripts/afk-loop <index path beside the spec>`'
}
checks+=" us5ac2"

res=$(for c in $checks; do "$c"; done)
if [ -n "$res" ]; then printf '%s\n' "$res"; fail=1; fi
[ $fail = 1 ] || echo "OK fix-lines-skills-test:$checks"
exit $fail
