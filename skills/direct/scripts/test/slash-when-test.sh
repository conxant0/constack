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
  { printf '# X\n\nStatus: approved\nBranch: b\nBase: origin/main\nDate: 2026-12-01\n\n## Problem\n\np\n\n## User stories\n\n### US-1 One\n\nAs the owner, I want x.\n\n'
    printf '%s\n' "$@"
    printf '\n## Decisions\n\n- d\n\n## Out of Scope\n\n- y\n\n## Manual check\n\n1. z\n'; } > "$f"
}

fix='is judged by what the model does when it follows a skill'"'"'s text, which no test can run. Fix: move the rule under "## Changes without a test" as "- wording: <what the skill now does>", and write the AC on a command the Testing seams line names (when the post command runs on a resolve file).'

spec "$d/s1.md" \
  "- US-1.AC1: Given a resolve file, when /resolve runs, then it asks the owner nothing." \
  "- US-1.AC2: Given a resolve file, when /resolve reruns, then it skips posted replies." \
  "- US-1.AC3: Given a resolve file, when /resolve has posted the replies, then it marks them done." \
  "- US-1.AC4: Given a blocked part, when the owner runs /unblock, then the part is todo."
first=$(grep -n -m1 '^- US-1.AC' "$d/s1.md" | cut -d: -f1)
want=
for n in 1 2 3 4; do want="$want$d/s1.md:$((first - 1 + n)): US-1.AC$n $fix"$'\n'; done
expect "US-1.AC1 a slash command as the When's actor, one line per AC" 1 "${want%$'\n'}" check-spec "$d/s1.md"

spec "$d/s2.md" "- US-1.AC1: Given /resolve wrote a resolve file, when the post command runs on it, then it posts each reply /resolve wrote."
expect "US-1.AC2 a slash command only in the Given or Then prints nothing" 0 "" check-spec "$d/s2.md"

spec "$d/s3.md" \
  "- US-1.AC1: Given a spec whose AC says \"when /resolve runs\", when the spec checker runs on it, then it prints one line." \
  "- US-1.AC2: Given a part that blocks when /resolve runs, when the post command runs on it, then it exits 0."
expect "US-1.AC3 a slash command inside the Given is not the When" 0 "" check-spec "$d/s3.md"

spec "$d/s4.md" \
  "- US-1.AC1: Given a folder, when ~/bin runs, then it exits 0." \
  "- US-1.AC2: Given a folder, when --dir=/tmp has files, then it lists them." \
  "- US-1.AC3: Given a machine, when the installer runs /usr/bin/env, then it prints the path."
expect "US-1.AC4 a path in the When is not a slash command" 0 "" check-spec "$d/s4.md"

wording='only says what a text says, which a test can only pin. Fix: move it under "## Changes without a test" as "- wording: <what the text now says>"; if code builds the text, name the code in the When (when the tool replies).'
removal='only says a removed thing stays removed. Fix: move it under "## Changes without a test" as "- removal: <what goes>"; if the code removes it while running, say what the code does in the Then (then the installer deletes the link).'
spec "$d/s5.md" \
  "- US-1.AC1: Given a doc, when the builder reads it, when it is long, then it splits it." \
  "- US-1.AC2: Given a doc that, when opened, logs, when read, then it says hi." \
  "- US-1.AC3: Given a link that when opened then stays removed, when the installer runs then it exits 0."
first=$(grep -n -m1 '^- US-1.AC' "$d/s5.md" | cut -d: -f1)
expect "US-1.AC5 the wording and removal lines read the When from the first when" 1 \
  "$d/s5.md:$first: US-1.AC1 $wording"$'\n'"$d/s5.md:$((first + 2)): US-1.AC3 $removal" check-spec "$d/s5.md"

[ $fail = 0 ] && echo "OK slash-when-test"
exit $fail
