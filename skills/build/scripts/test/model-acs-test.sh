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

fix='is judged by what the model says, which no test can run. Fix: put the rule under "## Changes without a test" as "- wording: <the rule the agent'"'"'s text carries>", and write the AC on the eval (Given an answer that <breaks the rule>, when the eval grades it, then it fails); if the Then is only about what the code shows, name the code in the When (when the page shows the reply).'

wordfix='only says what a text says, which a test can only pin. Fix: move it under "## Changes without a test" as "- wording: <what the text now says>"; if code builds the text, name the code in the When (when the tool replies).'

spec "$d/ac1.md" "- US-1.AC1: Given a CRM push request, when the agent answers, then it says it can't do that from this chat."
first=$(grep -n -m1 '^- US-1.AC' "$d/ac1.md" | cut -d: -f1)
expect "US-1.AC1 agent answers" 1 "$d/ac1.md:$first: US-1.AC1 $fix" check-spec "$d/ac1.md"

spec "$d/ac2.md" \
  "- US-1.AC1: Given x, When The Model Replies, then y." \
  "- US-1.AC2: Given x, when the ASSISTANT responds, then y." \
  "- US-1.AC3: Given x, When the answer is SHOWN, then y." \
  "- US-1.AC4: Given x, when the answer is read, then y." \
  "- US-1.AC5: Given x, when asked, then The Agent's Search keeps the earlier filters." \
  "- US-1.AC6: Given x, when asked, then the agent’s search keeps the earlier filters." \
  "- US-1.AC7: GIVEN ANY ANSWER, when asked, then y." \
  "- US-1.AC8: Given any answer, when the model replies, then y."
want=
first=$(grep -n -m1 '^- US-1.AC' "$d/ac2.md" | cut -d: -f1)
for n in 1 2 3 4 5 6 7 8; do want="$want$d/ac2.md:$((first - 1 + n)): US-1.AC$n $fix"$'\n'; done
expect "US-1.AC2 every phrase, any case, one line per AC" 1 "${want%$'\n'}" check-spec "$d/ac2.md"

spec "$d/ac3.md" \
  "- US-1.AC1: Given the get_seller_profile description, when read, then it says ... the agent says so and does not guess." \
  "- US-1.AC2: Given x, when the search tool's description is read, then it tells the agent to say the organization is not in our data." \
  "- US-1.AC3: Given an answer with a table, when the page shows it, then y." \
  "- US-1.AC4: Given x, when b, then it quotes \`when the model replies\`, \`When the assistant responds\`, \`when the answer is shown\`, \`when the answer is read\`." \
  "- US-1.AC5: Given x, when b, then it quotes \`the agent's search\`, \`the agent’s search\` and \`Given any answer\`."
perl -i -pe 's/^- d$/- when the agent answers, d/; s/^- y$/- when the agent answers, y/' "$d/ac3.md"
first=$(grep -n -m1 '^- US-1.AC' "$d/ac3.md" | cut -d: -f1)
expect "US-1.AC3 page, Decisions, Out of Scope and backticks print nothing; rule text read is wording" 1 "$d/ac3.md:$first: US-1.AC1 $wordfix" check-spec "$d/ac3.md"

spec "$d/w1.md" "- US-1.AC1: Given the build instructions, when a builder reads the test step, then it says to import a helper."
first=$(grep -n -m1 '^- US-1.AC' "$d/w1.md" | cut -d: -f1)
expect "wording US-1.AC1 builder reads" 1 "$d/w1.md:$first: US-1.AC1 $wordfix" check-spec "$d/w1.md"

spec "$d/w2.md" \
  "- US-1.AC1: Given x, when READ, then y." \
  "- US-1.AC2: Given x, When it is read, then y." \
  "- US-1.AC3: Given x, when They Are Read, then y." \
  "- US-1.AC4: Given x, when the Agent reads the rules, then y." \
  "- US-1.AC5: Given x, when a reviewer reads it, then y." \
  "- US-1.AC6: Given x, when the grader reads it, then y." \
  "- US-1.AC7: Given x, when a helper reads it, then y." \
  "- US-1.AC8: Given x, when the OWNER READS it, then y." \
  "- US-1.AC9: Given x, when the model reads it, then y."
want=
first=$(grep -n -m1 '^- US-1.AC' "$d/w2.md" | cut -d: -f1)
for n in 1 2 3 4 5 6 7 8 9; do want="$want$d/w2.md:$((first - 1 + n)): US-1.AC$n $wordfix"$'\n'; done
expect "wording US-1.AC1 every When, any case" 1 "${want%$'\n'}" check-spec "$d/w2.md"

spec "$d/w3.md" \
  "- US-1.AC1: Given a config with a bad mode, when the script reads the file, then it exits 2." \
  "- US-1.AC2: Given a page, when a customer reads it, then it shows the price." \
  "- US-1.AC3: Given the helper reads the config, when the script runs, then it exits 2." \
  "- US-1.AC4: Given a step, when it runs, then the builder reads the log." \
  "- US-1.AC5: Given a page, when the reviewer later reads it, then it shows the price."
expect "wording US-1.AC1 a script or a customer reading, reads outside the When, or a word before reads prints nothing" 0 "" check-spec "$d/w3.md"

removefix='only says a removed thing stays removed. Fix: move it under "## Changes without a test" as "- removal: <what goes>"; if the code removes it while running, say what the code does in the Then (then the installer deletes the link).'
spec "$d/r1.md" "- US-1.AC1: Given the skills folder, when it is listed, then the quick skill no longer exists and no instruction refers to it."
first=$(grep -n -m1 '^- US-1.AC' "$d/r1.md" | cut -d: -f1)
expect "removal US-1.AC2 no longer exists" 1 "$d/r1.md:$first: US-1.AC1 $removefix" check-spec "$d/r1.md"

spec "$d/r2.md" \
  "- US-1.AC1: Given x, when b, then the old step Stays Deleted." \
  "- US-1.AC2: Given x, when b, then the flag STAYS REMOVED." \
  "- US-1.AC3: Given x, when b, then the prompt stays gone." \
  "- US-1.AC4: Given x, when b, then A Test Fails If it comes back." \
  "- US-1.AC5: Given x, when b, then the helpers No Longer Exist."
want=
first=$(grep -n -m1 '^- US-1.AC' "$d/r2.md" | cut -d: -f1)
for n in 1 2 3 4 5; do want="$want$d/r2.md:$((first - 1 + n)): US-1.AC$n $removefix"$'\n'; done
expect "removal US-1.AC2 every phrase, any case" 1 "${want%$'\n'}" check-spec "$d/r2.md"

spec "$d/r3.md" "- US-1.AC1: Given a link whose target no longer exists, when the installer runs, then the link is deleted and it prints pruned."
expect "removal US-1.AC2 the phrase in the Given prints nothing" 0 "" check-spec "$d/r3.md"

cwt() {
  local f=$1; shift
  printf '%s\n' "$@" > "$d/cwt.lines"
  awk -v lf="$d/cwt.lines" '/^## Decisions/ { print "## Changes without a test"; print ""; while ((getline l < lf) > 0) print l; print "" } { print }' "$f" > "$f.t" && mv "$f.t" "$f"
}
cwtfix='this line under "## Changes without a test" does not start "- removal: " or "- wording: ". Fix: start it with one of them, followed by what changes, or write it as an AC if a user or caller would notice it break.'
ok_ac="- US-1.AC1: Given a, when b, then c."
for bad in '- cleanup: tidy the folder' '- removal:' '- Removal: x'; do
  spec "$d/c1.md" "$ok_ac"; cwt "$d/c1.md" '- removal: the quick skill' '' '- wording: the test step says to import a helper' "$bad"
  ln=$(grep -n -m1 -xF -- "$bad" "$d/c1.md" | cut -d: -f1)
  expect "changes US-1.AC3 [$bad]" 1 "$d/c1.md:$ln: $cwtfix" check-spec "$d/c1.md"
done
spec "$d/c2.md" "$ok_ac"; cwt "$d/c2.md" '- removal: the quick skill' '- wording: the test step says to import a helper'
expect "changes US-1.AC3 two good lines print nothing" 0 "" check-spec "$d/c2.md"
spec "$d/c3.md" "$ok_ac"; cwt "$d/c3.md"
expect "changes US-1.AC3 empty section prints nothing" 0 "" check-spec "$d/c3.md"

spec "$d/o1.md" \
  "- US-1.AC1: Given x, when the agent answers, then the old rule stays deleted." \
  "- US-1.AC2: Given the rules, when the agent reads them, then the old line stays deleted." \
  "- US-1.AC3: Given x, when b, then the flag stays removed." \
  "- US-1.AC4: Given any answer, when the agent reads it, then it says hi."
first=$(grep -n -m1 '^- US-1.AC' "$d/o1.md" | cut -d: -f1)
expect "US-1.AC4 one line per AC: model, then wording, then removal" 1 "$d/o1.md:$first: US-1.AC1 $fix
$d/o1.md:$((first + 1)): US-1.AC2 $wordfix
$d/o1.md:$((first + 2)): US-1.AC3 $removefix
$d/o1.md:$((first + 3)): US-1.AC4 $fix" check-spec "$d/o1.md"

[ $fail = 0 ] && echo "OK model-acs-test"
exit $fail
