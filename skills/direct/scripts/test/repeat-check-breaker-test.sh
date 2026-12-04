#!/usr/bin/env bash
# repeat-check-breaker-test.sh [python]: the repeat-check cases the P1 breaker's patches got past.
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/repeat-check
d=$(mktemp -d); trap 'chmod -R u+rw "$d"; rm -rf "$d"' EXIT
fail=0
IDX=$d/index.md; REV=$d/review.md
printf '# X: final review\n\n## Acceptance criteria\n\n| AC | Red commit | Test checks the AC | Note |\n|---|---|---|---|\n| US-1.AC2 | abc123 | no | |\n' > "$REV"

write_index() { # write_index <Parts lines> [<Rulings lines>]
  printf '# X: build index\n\n## Parts\n\n- P1: US-1.AC2, US-1.AC3; files: a.tsx\n%s\n\n## Rulings\n%s\n' "$1" "${2:-}" > "$IDX"
}
run_case() { # run_case <case> <exit> <output> <args...>
  local name=$1 code=$2 want=$3 out rc; shift 3
  out=$("$tool" "$@" 2>&1); rc=$?
  if [ "$rc" != "$code" ] || [ "$out" != "$want" ]; then
    printf 'FAIL repeat-check %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$code" "$want"; fail=1
  fi
}

write_index '- F05: US-1.AC3; files: a.test.tsx; fixes: review.md Acceptance criteria rows US-1.AC2, US-1.AC3'
run_case "US-1.AC2: a fix line cites the criterion's row but lists only another criterion" 0 "" "$IDX" "$REV"

F03='- F03: US-1.AC2; files: a.test.tsx; fixes: review.md Acceptance criteria row US-1.AC2'
write_index "$F03" 'US-1.AC2 (fable): repeat, chose: tighten'
run_case "US-1.AC3: the ruling line exactly as the criterion writes it" 0 "" "$IDX" "$REV"

PASS="Fix: pass the feature's index and its review: repeat-check docs/work/<feature>/index.md docs/work/<feature>/review.md."
write_index "$F03"; chmod 000 "$IDX"
if [ ! -r "$IDX" ]; then
  run_case "US-1.AC6: an index that exists but cannot be read" 2 "FAIL repeat-check: cannot read $IDX. $PASS" "$IDX" "$REV"
fi
chmod 644 "$IDX"

[ $fail = 0 ] && echo "OK repeat-check-breaker-test"
exit $fail
