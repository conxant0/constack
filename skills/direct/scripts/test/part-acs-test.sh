#!/usr/bin/env bash
set -u
. "$(dirname "$0")/../part-acs.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL part-acs-test: $*"; fail=1; }
idx=$d/index.md
printf '# X: build index\n\n## Notes\n\n- P1: US-7.AC7\n\n## Parts\n\n- P1: US-1.AC1, US-1.AC2b; files: app.txt, docs/US-9.AC9.md\n- P10: US-3.AC3; files: b.txt\n\n## Rulings\n\n- P1: US-8.AC8\n' > "$idx"

out=$(part_acs "$idx" P1); rc=$?
want='US-1.AC1
US-1.AC2b'
[ $rc = 0 ] && [ "$out" = "$want" ] || bad "P1 gave exit $rc and:
$out
want (exit 0):
$want
Fix: part_acs in skills/direct/scripts/part-acs.sh prints one AC id per line, read only from the part's line under ## Parts and only from the text before \"; files:\"."

out=$(part_acs "$idx" P9); rc=$?
[ $rc = 1 ] && [ -z "$out" ] || bad "a part with no line under ## Parts gave exit $rc and '$out', want exit 1 and no output. Fix: part_acs exits 1 when the index has no \"- <part>:\" line under ## Parts."

[ $fail = 0 ] && echo "OK part-acs-test"
exit $fail
