#!/usr/bin/env bash
set -u
d=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL suite-index-test: $1"; echo "Fix: $2"; fail=1; }
suite=$(cd "$(dirname "$0")/.." && pwd)/suite
. "$(dirname "$0")/lib-fixture.sh"
fx_repo "$d/r"
git -C "$d/r" worktree add -q -b wt "$d/w"
mkdir -p "$d/w/docs/work/f"
top=$(git -C "$d/w" rev-parse --show-toplevel)
idx=$d/w/docs/work/f/index.md

runs() { # runs <label> <exit code> <Test command line>
  printf '# F: build index\n\nBase: HEAD\n%s\nTest command: `exit 9`\n' "$3" > "$idx"
  rm -f "$d/ran"
  out=$("$suite" "$idx" 2>&1); rc=$?
  [ "$rc" = "$2" ] || bad "US-1.AC6 $1: exit $rc, want $2 (the Test command's code): $out" \
    "run the first \"Test command:\" line's command, backticks stripped, and exit with its exit code."
  [ "$(cat "$d/ran" 2> /dev/null)" = "$top" ] || bad "US-1.AC6 $1: the command ran in '$(cat "$d/ran" 2> /dev/null)', want $top, the top folder of the worktree holding the index" \
    "run the Test command from git -C <index folder> rev-parse --show-toplevel, not the main checkout."
}
runs 'in backticks' 3 "Test command: \`pwd -P > '$d/ran'; exit 3\`"
runs 'with no backticks' 4 "Test command: pwd -P > '$d/ran'; exit 4"

refuses() { # refuses <label> <index path> <Fix text>
  rm -f "$d/ran"
  out=$("$suite" "$2" 2>&1); rc=$?
  [ "$rc" = 2 ] || bad "US-1.AC6 $1: exit $rc, want 2: $out" "stop with exit 2 when the index cannot give a Test command."
  [ ! -e "$d/ran" ] || bad "US-1.AC6 $1: the command ran" "check the index before taking the turn or running anything."
  case $out in
    "ERROR $2: "*". Fix: $3") [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 1 ] || bad "US-1.AC6 $1: want one line, got: $out" "print only the ERROR line." ;;
    *) bad "US-1.AC6 $1: want the line 'ERROR $2: <problem>. Fix: $3', got: $out" "print that one line, the shape review-lanes uses." ;;
  esac
}
refuses 'the index file does not exist' "$d/w/docs/work/f/missing.md" 'pass the path of an existing index.md: suite <index.md>.'
printf '# F: build index\n\nBase: HEAD\n' > "$idx"
refuses 'no "Test command:" line' "$idx" 'add the full suite command to the index (skills/direct/assets/index-template.md).'
printf '# F: build index\n\nBase: HEAD\nTest command:\n' > "$idx"
refuses 'an empty "Test command:" line' "$idx" 'add the full suite command to the index (skills/direct/assets/index-template.md).'
printf '# F: build index\n\nBase: HEAD\nTest command: `pwd -P > %s` (note)\n' "'$d/ran'" > "$idx"
refuses 'text after the closing backtick' "$idx" 'keep only the command on that line.'

[ $fail = 0 ] && echo "OK suite-index-test"
exit $fail
