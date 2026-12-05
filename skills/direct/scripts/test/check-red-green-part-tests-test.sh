#!/usr/bin/env bash
# check-red-green-part-tests-test.sh [<python>]: with --part-tests, HEAD runs only the test files the part's commits
# since its start add or change, so an older failing test outside the part does not fail it. When it cannot narrow
# them, HEAD runs the whole verify command once, waiting for the repo's turn.
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$s/test/lib-suite.sh"
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-part-tests-test) || { echo "$py"; exit 1; }
trap 'kill -9 $(cat "$d/check.pid" 2> /dev/null) 2> /dev/null; suite_kill_all; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL check-red-green-part-tests-test: $1"; echo "Fix: $2"; fail=1; }
r=$d/r
verify() { fe_verify "$py" "$(fe_step 'bun run test')"; }

index() { # index <part's ACs, or "none (wording)">: $d/index.md, whose part P1 holds them
  printf '# X: build index\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | doing |\n\n## Parts\n\n- P1: %s; files: pkg\n\n## Rulings\n' "$1" > "$d/index.md"
}

check() { # check: run the check with the part-tests option on the part P1 of $r, from $start; sets out, rc, head
  head=$(git -C "$r" rev-parse HEAD)
  out=$("$s/check-red-green.sh" --part-tests "$r" "$base" "$(verify)" "$d/index.md:P1" "$start" 2>&1); rc=$?
}

narrow() { # narrow <name> <file> <value that breaks a part test> <text of that test's failure> <red file> <text>... -- <green file> <text>...
  local name=$1 brk=$2 val=$3 want=$4 red=(); shift 4
  while [ "$1" != -- ]; do red+=("$1" "$2"); shift 2; done; shift
  fe_repo "$r"; index US-1.AC1
  fx_commit "$r" 'chore: older tests' pkg/tests/test_old.py "$(printf 'def test_old():\n    assert False')" pkg/web/old.test.ts 'exit 1' > /dev/null
  start=$(git -C "$r" rev-parse HEAD)
  fx_commit "$r" 'test(US-1.AC1): red' "${red[@]}" > /dev/null
  fx_commit "$r" 'feat(US-1.AC1): green' "$@" > /dev/null
  check
  [ $rc = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}: part tests only" <<<"$out" ||
    bad "US-3.AC1 $name: exit $rc, want 0 and the line OK   green HEAD ${head:0:8}: part tests only: $out" \
      "with --part-tests, run at HEAD only the test files the part's commits in <start>..HEAD add or change, narrowed as a red commit's files, and print that line."
  fx_commit "$r" 'refactor: breaks a part test' "$brk" "$val" > /dev/null
  check
  [ $rc = 1 ] && grep -E "^FAIL green HEAD ${head:0:8}: " <<<"$out" | grep -qF "$want" ||
    bad "US-3.AC1 $name, a part test failing: exit $rc, want 1 and a FAIL green HEAD ${head:0:8} line holding \"$want\": $out" \
      "print FAIL green HEAD with the failing part test's line (last_line of the part tests' output)."
  [ "$(fe_lines "$FE_COUNT")" = 0 ] || bad "US-3.AC1 $name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 0" \
    "with --part-tests and part test files it can narrow, never run the whole verify command."
  ! grep -qx 'web:' "$FE_LOG" 2> /dev/null || bad "US-3.AC1 $name: the frontend runner ran the whole package: $(cat "$FE_LOG")" \
    "pass the runner only the part's own frontend test files."
}

narrow "one backend test file" pkg/src.py 'X = 3' 'test_new.py::test_new' \
  pkg/tests/test_new.py "$(be_test 2)" -- pkg/src.py 'X = 2'
narrow "one backend and one frontend test file" pkg/web/app.txt 3 'expected 2 in app.txt (a.test.ts)' \
  pkg/tests/test_new.py "$(be_test 2)" pkg/web/a.test.ts "$(fe_test a.test.ts 2)" -- pkg/src.py 'X = 2' pkg/web/app.txt 2

check_start() { # check_start: the check of check() in the background; $d/check.out, .pid, .rc
  rm -f "$d"/check.*
  ( "$s/check-red-green.sh" --part-tests "$r" "$base" "$(verify)" "$d/index.md:P1" "$start" > "$d/check.out" 2>&1 & echo $! > "$d/check.pid"; wait $!; echo $? > "$d/check.rc" ) > /dev/null 2>&1 &
}

full() { # full <name> <file> <text>...: the part's one commit adds them while a full run of the repo goes in worktree w
  local name=$1 head rc; shift
  fe_repo "$r"; index 'none (wording)'
  rm -rf "$d/w"; suite_repo "$r" "$d/w"
  base=$(git -C "$r" rev-parse HEAD); start=$base
  head=$(fx_commit "$r" 'chore: the part' "$@")
  suite_start "$d/w"
  suite_holding "$d/w" || bad "US-3.AC2 $name: the suite script's full run did not start its Test command: $(cat "$SUITE_CTL/w.out" "$SUITE_CTL/w.err" 2>&1)" \
    "make skills/direct/scripts/suite run the index's Test command."
  check_start
  suite_wait 5 grep -q '^WAIT suite: ' "$d/check.out" ||
    bad "US-3.AC2 $name: the check printed no WAIT line while a full run of the repo was going: $(cat "$d/check.out")" \
      "when the part's own test files cannot be narrowed, run the whole verify command at HEAD, after taking the repo's turn (run_tests)."
  [ "$(fe_lines "$FE_COUNT")" = 0 ] || bad "US-3.AC2 $name: the full Test command ran while another full run of the repo was going" \
    "take the repo's turn before running the whole verify command at HEAD."
  suite_end "$d/w"
  rc=$(suite_wait 30 test -s "$d/check.rc" && cat "$d/check.rc")
  [ "$rc" = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}" "$d/check.out" ||
    bad "US-3.AC2 $name: exit '$rc', want 0 and the line OK   green HEAD ${head:0:8}: $(cat "$d/check.out")" \
      "when the part's own test files cannot be narrowed (none, a shell test, two test roots), run the whole verify command at HEAD and print OK   green HEAD <sha8> with nothing after it."
  [ "$(fe_lines "$FE_COUNT")" = 1 ] || bad "US-3.AC2 $name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 1 (HEAD)" \
    "when one of the part's test files cannot run alone, run the whole verify command once at HEAD instead of narrowing to the others."
  rc=$(suite_rc "$d/w")
  [ "$rc" = 0 ] || bad "US-3.AC2 $name: the suite script's run exited '$rc', want 0" "exit with the Test command's exit code."
}

full "the part changes no test file" pkg/src.py 'X = 2'
full "a shell test" tests/ac.sh 'exit 0'
full "one backend and one shell test file" pkg/tests/test_new.py "$(be_test 1)" pkg/tests/check.sh 'exit 0'
full "backend test files under two test roots" pkg/tests/test_new.py "$(be_test 1)" lib/tests/test_b.py "$(printf 'def test_b():\n    assert True')"

[ $fail = 0 ] && echo "OK check-red-green-part-tests-test"
exit $fail
