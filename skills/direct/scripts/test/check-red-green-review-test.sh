#!/usr/bin/env bash
# check-red-green-review-test.sh [<python>]: cases the P3 reviews found untested. A guard commit whose test file the
# check cannot narrow runs the whole verify command only while it holds the repo's turn; with --part-tests, a test file
# the part only changes counts as its own, and a part test file the narrowed command would not run means a full run.
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$s/test/lib-suite.sh"
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-review-test) || { echo "$py"; exit 1; }
trap 'kill -9 $(cat "$d/check.pid" 2> /dev/null) 2> /dev/null; suite_kill_all; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL check-red-green-review-test: $1"; echo "Fix: $2"; fail=1; }
o=$SUITE_CTL log=$d/full.log

# full.sh <log> <suite-lock.sh>: the fake whole Test command; logs "start <commit> <epoch s> <folder of the run holding
# the repo's turn, or nobody>" (asked of suite_lock_take with a 0 s limit) and "end <commit> <epoch s>", runs tests/*.sh
cat > "$d/full.sh" <<'EOF'
held=$(bash -c '. "$1"; SUITE_LOCK_LIMIT_SECONDS=0 suite_lock_take . && suite_lock_release' _ "$2" 2>&1 |
  sed -n 's/^WAIT suite: a full run of this repo is going in \(.*\) since .*/\1/p')
echo "start $(git rev-parse HEAD) $(date +%s) ${held:-nobody}" >> "$1"
rc=0
for t in tests/*.sh; do [ ! -f "$t" ] || bash "$t" || rc=1; done
echo "end $(git rev-parse HEAD) $(date +%s)" >> "$1"
exit $rc
EOF

name="US-2.AC2 a guard commit it cannot narrow"
suite_repo "$d/r" "$d/w"
topr=$(git -C "$d/r" rev-parse --show-toplevel) topw=$(git -C "$d/w" rev-parse --show-toplevel)
base=$(fx_commit "$d/w" 'chore: app' app.txt 1)
{ echo 'Mutation: app.txt: 1 -> 3 -> tests/g1.sh fails'; echo '```diff'; patch_of "$d/w" app.txt 3; echo '```'; } > "$d/body"
guard=$(fx_guard "$d/w" US-1.AC1 tests/g1.sh 'grep -qx 1 app.txt' "$d/body")
suite_start "$d/r"
suite_holding "$d/r" || bad "$name: the suite script's full run did not start its Test command: $(cat "$o/r.out" "$o/r.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command."
( "$s/check-red-green.sh" "$d/w" "$base" "sh $d/full.sh $log $s/suite-lock.sh" > "$d/check.out" 2>&1 & echo $! > "$d/check.pid"; wait $!; echo $? > "$d/check.rc" ) > /dev/null 2>&1 &
suite_wait 10 grep -qF "WAIT suite: a full run of this repo is going in $topr since " "$d/check.out" ||
  bad "$name: the check printed no WAIT line naming $topr: $(cat "$d/check.out")" \
    "run the guard commit's tests through run_tests, which takes the repo's turn before the whole verify command."
sleep 1
[ ! -s "$log" ] || bad "$name: the check ran the whole verify command while the other full run was going: $(cat "$log")" \
  "run the guard commit's tests, and its Mutation re-run, through run_tests, which waits for the repo's turn."
suite_end "$d/r"
rc=$(suite_rc "$d/r")
[ "$rc" = 0 ] || bad "$name: the suite script's run exited '$rc', want 0" "exit with the Test command's exit code."
rc=$(suite_wait 30 test -s "$d/check.rc" && cat "$d/check.rc")
[ "$rc" = 0 ] && grep -qxF "OK   guard US-1.AC1 ${guard:0:8}: Mutation: app.txt: 1 -> 3 -> tests/g1.sh fails" "$d/check.out" &&
  grep -qxF "OK   green HEAD ${guard:0:8}" "$d/check.out" ||
  bad "$name: the check exited '$rc', want 0, an OK guard line and OK   green HEAD ${guard:0:8}: $(cat "$d/check.out")" \
    "release the turn after each full run (suite_lock_release), so the check's next full run can take it."
[ "$(grep -c '^start ' "$log")" = 3 ] || bad "$name: the check ran the whole verify command $(grep -c '^start ' "$log") times, want 3 (the guard, its Mutation, HEAD): $(cat "$log")" \
  "run the whole verify command for a guard commit whose test files cannot be narrowed, with and without its Mutation patch."
end=$(cat "$o/r.end" 2> /dev/null)
while read -r _ sha at holder; do
  [ -n "$end" ] && [ "$at" -ge "$end" ] || bad "$name: the check's full run at ${sha:0:8} started at $at, before the other run ended at $end" \
    "start the whole verify command only once the check holds the repo's turn."
  [ "$holder" = "$topw" ] || bad "$name: the check's full run at ${sha:0:8} ran while '$holder' held the repo's turn, want the check ($topw)" \
    "hold the repo's turn (run_tests) for every run of the whole verify command: the guard's, its Mutation re-run, a red commit's, HEAD's."
done < <(grep '^start ' "$log")

name="US-3.AC1 a part that only changes an existing backend test file"
r=$d/p; fe_repo "$r"
fx_commit "$r" 'chore: older tests' pkg/tests/test_new.py "$(be_test 1)" \
  pkg/tests/test_old.py "$(printf 'def test_old():\n    assert False')" pkg/web/old.test.ts 'exit 1' > /dev/null
start=$(git -C "$r" rev-parse HEAD)
printf '# X: build index\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | doing |\n\n## Parts\n\n- P1: US-1.AC1; files: pkg\n\n## Rulings\n' > "$d/index.md"
fx_commit "$r" 'test(US-1.AC1): red' pkg/tests/test_new.py "$(be_test 2)" > /dev/null
head=$(fx_commit "$r" 'feat(US-1.AC1): green' pkg/src.py 'X = 2')
out=$("$s/check-red-green.sh" --part-tests "$r" "$base" "$(fe_verify "$py" "$(fe_step 'bun run test')")" "$d/index.md:P1" "$start" 2>&1); rc=$?
[ $rc = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}: part tests only" <<<"$out" ||
  bad "$name: exit $rc, want 0 and the line OK   green HEAD ${head:0:8}: part tests only: $out" \
    "count as the part's own test files every test file its commits in <start>..HEAD add or change (git diff --diff-filter=AMR), not only the added ones."
[ "$(fe_lines "$FE_COUNT")" = 0 ] || bad "$name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 0" \
  "with --part-tests and a changed test file it can narrow, run only that file at HEAD."

name="US-3.AC2 a test_*.py and a *_test.py in one tests root"
r=$d/q; fe_repo "$r"
suite_repo "$r" "$d/qw"
base=$(git -C "$r" rev-parse HEAD)
printf '# X: build index\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | doing |\n\n## Parts\n\n- P1: none (wording); files: pkg\n\n## Rulings\n' > "$d/index.md"
head=$(fx_commit "$r" 'chore: the part' pkg/tests/test_a.py "$(printf 'def test_a():\n    assert True')" \
  pkg/tests/b_test.py "$(printf 'def test_b():\n    assert True')")
suite_start "$d/qw"
suite_holding "$d/qw" || bad "$name: the suite script's full run did not start its Test command: $(cat "$o/qw.out" "$o/qw.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command."
rm -f "$d"/check.*
( "$s/check-red-green.sh" --part-tests "$r" "$base" "$(fe_verify "$py" "$(fe_step 'bun run test')")" "$d/index.md:P1" "$base" > "$d/check.out" 2>&1 &
  echo $! > "$d/check.pid"; wait $!; echo $? > "$d/check.rc" ) > /dev/null 2>&1 &
suite_wait 5 grep -q '^WAIT suite: ' "$d/check.out" ||
  bad "$name: the check printed no WAIT line while a full run of the repo was going: $(cat "$d/check.out")" \
    "with --part-tests, run the whole verify command at HEAD (taking the repo's turn) unless the narrowed command runs every part test file; pytest_cmd passes only test_*.py files."
[ "$(fe_lines "$FE_COUNT")" = 0 ] || bad "$name: the full Test command ran while another full run of the repo was going" \
  "take the repo's turn before running the whole verify command at HEAD."
suite_end "$d/qw"
rc=$(suite_wait 30 test -s "$d/check.rc" && cat "$d/check.rc")
[ "$rc" = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}" "$d/check.out" ||
  bad "$name: exit '$rc', want 0 and the line OK   green HEAD ${head:0:8}: $(cat "$d/check.out")" \
    "fall back to the whole verify command, with today's OK green HEAD line, when a part test file is one the narrowed command does not name."
[ "$(fe_lines "$FE_COUNT")" = 1 ] || bad "$name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 1 (HEAD)" \
  "run the whole verify command once at HEAD when a part test file is one the narrowed command does not name."
rc=$(suite_rc "$d/qw")
[ "$rc" = 0 ] || bad "$name: the suite script's run exited '$rc', want 0" "exit with the Test command's exit code."

name="US-2.AC2 a folder outside any git worktree"
mkdir "$d/nogit"
out=$(GIT_CEILING_DIRECTORIES=$d "$s/check-red-green.sh" "$d/nogit" HEAD true 2>&1); rc=$?
[ $rc = 2 ] && grep -qxF "ERROR suite: $d/nogit is not inside a git worktree. Fix: pass a folder inside a worktree of the repo whose full run this is." <<<"$out" ||
  bad "$name: exit $rc, want 2 and the ERROR suite: line saying $d/nogit is not inside a git worktree, with its Fix: $out" \
    "exit 2 when suite_lock_take cannot find the folder's repo, keeping its line: ERROR suite: <folder> is not inside a git worktree. Fix: pass a folder inside a worktree of the repo whose full run this is."

[ $fail = 0 ] && echo "OK check-red-green-review-test"
exit $fail
