#!/usr/bin/env bash
# model-acs-test.sh: wf check-spec flags ACs judged by what the model says; decide.md escalates stand-in proofs.
set -u
here=$(cd "$(dirname "$0")" && pwd)
wf=$here/../wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

expect() { # expect <name> <exit> <output> <wf args...>
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$wf" "$@" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}

spec() { # spec <file> <AC lines...>: a clean spec whose first given AC sits on line 20
  local f=$1; shift
  { printf '# X\n\nStatus: approved\nBranch: b\nBase: origin/main\nDate: 2026-12-01\n\n## Problem\n\np\n\n## User stories\n\n### US-1 One\n\nAs the owner, I want x.\n\nmore\n\n'
    printf '%s\n' "$@"
    printf '\n## Decisions\n\n- d\n\n## Out of Scope\n\n- y\n\n## Manual check\n\n1. z\n'; } > "$f"
}

fix="is judged by what the model says, which no test can run. Fix: split it into an AC on the agent's rules (Given the agent's rules, when read, then they say <the rule>) and an AC on the eval (Given the eval questions, when read, then one asks <this AC's example> and its grading fails an answer that <breaks the rule>); if the Then is only about what the code shows, name the code in the When (when the page shows the reply)."

spec "$d/ac1.md" "- US-1.AC1: Given a CRM push request, when the agent answers, then it says it can't do that from this chat."
expect "US-1.AC1 agent answers" 1 "$d/ac1.md:20: US-1.AC1 $fix" check-spec "$d/ac1.md"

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
for n in 1 2 3 4 5 6 7 8; do want="$want$d/ac2.md:$((19 + n)): US-1.AC$n $fix"$'\n'; done
expect "US-1.AC2 every phrase, any case, one line per AC" 1 "${want%$'\n'}" check-spec "$d/ac2.md"

[ $fail = 0 ] && echo "OK model-acs-test"
exit $fail
