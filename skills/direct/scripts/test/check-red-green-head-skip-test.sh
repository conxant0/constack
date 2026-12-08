#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-helper-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-head-skip-test) || { echo "$py"; exit 1; }
printf 'delivers=block\nguard-patch=warn\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf
fail=0
r=$d/r
bad() { echo "FAIL check-red-green-head-skip-test: $1"; echo "Fix: $2"; fail=1; }

fe_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
hf_index US-1.AC1 "$d/index.md"
fx_commit "$r" 'test(US-1.AC1): red' pkg/web/a.test.ts 'exit 0' > /dev/null
head=$(fx_commit "$r" 'chore: a shell test' pkg/tests/x.sh 'exit 0')
out=$("$s/check-red-green.sh" --part-tests "$r" "$base" "$(fe_verify "$py" "$(fe_step 'bun run test')")" "$d/index.md:P1" "$base" 2>&1); rc=$?
grep -qxF "SKIP green HEAD ${head:0:8}: an earlier check failed. Fix: fix the FAIL lines above and run the check again." <<<"$out" ||
  bad "US-1.AC3 a FAIL, then a HEAD run of the whole Test command with --part-tests: no SKIP green HEAD line: $out" \
    "skip HEAD's run whenever the command to run is the whole Test command and a FAIL line is printed, with or without --part-tests."
[ "$(fe_lines "$FE_COUNT")" = 0 ] || bad "US-1.AC3 with --part-tests: the full Test command ran $(fe_lines "$FE_COUNT") times, want 0" \
  "start no run of the whole Test command after a FAIL line."

[ $fail = 0 ] && echo "OK check-red-green-head-skip-test"
exit $fail
