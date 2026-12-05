#!/usr/bin/env bash
# check-red-green-part-tests-test.sh [<python>]: with --part-tests, HEAD runs only the test files the part's commits
# since its start add or change, so an older failing test outside the part does not fail it.
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(cd "$(mktemp -d)" && pwd -P)
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-part-tests-test) || { echo "$py"; exit 1; }
trap 'rm -rf "$d"' EXIT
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

[ $fail = 0 ] && echo "OK check-red-green-part-tests-test"
exit $fail
