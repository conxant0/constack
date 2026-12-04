#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-frontend-fallback-test) || { echo "$py"; exit 1; }
fail=0
bad() { printf 'FAIL check-red-green-frontend-fallback-test %s\n%s\n' "$1" "$out"; fail=1; }

full() { # full <name> <runner> <frontend steps, FE_BIN written as @BIN@> <want runner log> <green pairs> -- <red pairs>
  local name=$1 runner=$2 steps=$3 log=$4 green=() r=$d/r; shift 4
  while [ "$1" != -- ]; do green+=("$1" "$2"); shift 2; done; shift
  fe_repo "$r" "$runner"
  fx_commit "$r" 'test(US-1.AC3): red' "$@" >/dev/null
  fx_commit "$r" 'feat(US-1.AC3): green' "${green[@]}" >/dev/null
  out=$("$s/check-red-green.sh" "$r" "$base" "$(fe_verify "$py" "${steps//@BIN@/$FE_BIN}")" 2>&1); rc=$?
  [ $rc = 0 ] || bad "$name: exit $rc, want 0"
  grep -qE '^OK   red US-1.AC3 [0-9a-f]{8}: expected 2 in app.txt \(a.test.ts\)$' <<<"$out" || bad "$name: no OK red line with the test's failure"
  grep -q '^OK   green HEAD' <<<"$out" || bad "$name: no OK green line"
  [ "$(fe_lines "$FE_COUNT")" = 2 ] || bad "$name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 2 (the red commit and HEAD)"
  [ "$(cat "$FE_LOG" 2>/dev/null)" = "$log" ] || bad "$name: runner calls were [$(cat "$FE_LOG" 2>/dev/null)], want [$log]"
}

a=$(fe_test a.test.ts 2)
one='(cd pkg/web && export PATH="@BIN@:$PATH" && RUN)'
both='{ export PATH="@BIN@:$PATH"; for p in web admin; do (cd pkg/$p && bun run test) || exit 1; done; }'
full "no run test step" bun "${one/RUN/bun x vitest}" $'web:\nweb:' \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$a"
full "npm run test" npm "${one/RUN/npm run test}" $'web:\nweb:' \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$a"
full "frontend tests in two packages" bun "$both" $'web:\nweb:\nadmin:' \
  pkg/web/app.txt 2 pkg/admin/app.txt 2 -- pkg/web/a.test.ts "$a" pkg/admin/b.test.ts "$(fe_test b.test.ts 2)"
full "a test file that is neither frontend nor backend" bun "${one/RUN/bun run test}" $'web:\nweb:' \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$a" pkg/web/__tests__/data.json '{}'

[ $fail = 0 ] && echo "OK check-red-green-frontend-fallback-test"; exit $fail
