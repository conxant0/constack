#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-fixture.sh"
export HOME=$d TMPDIR=$d/tmp; mkdir -p "$TMPDIR"
r=$d/r; repo "$r"; echo hi > "$r/a.txt"; save "$r"
git -C "$r" worktree add -q -b wt "$d/w"
idx=$d/w/docs/work/f/index.md; mkdir -p "$(dirname "$idx")"
index() { printf '# F: build index\n\nBase: HEAD\n%s\n' "$1" > "$idx"; }

for q in '`' ''; do
  index "Test command: ${q}pwd -P; exit 3$q"$'\nTest command: `exit 9`'
  expect "runs the first Test command from the worktree's top folder (quote '$q')" 3 "$d/w" "$s/suite" "$idx"
done
refuses() { # refuses <name> <Test command line> <Fix>
  index "$2"; rm -f "$d/ran"
  for tool in suite review-lanes; do
    out=$("$s/$tool" "$idx" $([ $tool = suite ] || echo HEAD) 2>&1); rc=$?
    [ $rc = 2 ] && [[ $out == "ERROR $idx: "*". Fix: $3" ]] && [ "$(wc -l <<<"$out")" -eq 1 ] || bad "$tool, $1: exit $rc: $out"
    [ ! -e "$d/ran" ] || bad "$tool, $1: a command ran"
  done
}
add='add the full suite command to the index (skills/direct/assets/index-template.md).' only='keep only the command on that line.'
refuses "no Test command line" "" "$add"
refuses "empty Test command line above a full one" $'Test command:\nTest command: `touch '"$d/ran"'`' "$add"
refuses "text after the closing backtick" "Test command: \`touch $d/ran\` (note)" "$only"
refuses "text after it that ends in a backtick" "Test command: \`touch $d/ran\` see \`notes\`" "$only"
expect "missing index" 2 "ERROR $d/none.md: no such index file. Fix: pass the path of an existing index.md: suite <index.md>." "$s/suite" "$d/none.md"

cd "$r" || exit 1
log=$r/.git/suite-runs.tsv; rm -f "$log"
utc() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
record() { # record <name> <line from the end> <kind> <dirty> <exit> <command>
  local line start end waited rest
  line=$(tail -n "$2" "$log" | head -n 1)
  IFS=$'\t' read -r start end waited rest <<<"$line"
  same "record: $1" "$rest" "$(printf '%s\t%s\tdirty: %s\t%s\t%s\t%s' "$3" "$(git rev-parse HEAD)" "$4" "$5" "$r" "$6")"
  [[ ! $start < $t0 && ! $end < $start && ! $end > $(utc) && $waited = 0 ]] || bad "record: $1: times or wait: $line"
}
t0=$(utc)
expect "--cmd" 0 suite-ok "$s/suite" --cmd "echo suite-ok"; record "exit 0" 1 single no 0 "echo suite-ok"
expect "--cmd exit code" 5 "" "$s/suite" --cmd "exit 5";    record "exit 5" 1 single no 5 "exit 5"
echo more >> a.txt; "$s/suite" --cmd true;                  record "uncommitted change" 1 single yes 0 true
git checkout -q a.txt
"$s/review-lanes" --cmd "[ -d .git ]" HEAD > /dev/null
record "failing clean lane" 2 clean-checkout no 1 "[ -d .git ]"; record "then the full lane" 1 full no 0 "[ -d .git ]"
"$s/review-lanes" --cmd true HEAD > /dev/null;              record "passing clean lane" 1 clean-checkout no 0 true
expect "empty --cmd" 2 'ERROR suite: empty command after --cmd. Fix: pass --cmd "<test command>".' "$s/suite" --cmd ""
"$s/suite" "$d/none.md" > /dev/null
same "one line per run that started" "$(wc -l < "$log" | tr -d ' ')" 6
rm "$log"; mkdir "$log"
expect "unwritable run log" 7 "WARN suite: the run record was not written to $log. Fix: make $log a file you can write (move away what is in its place); the next full run then leaves its record." "$s/suite" --cmd "exit 7"

exit $fail
