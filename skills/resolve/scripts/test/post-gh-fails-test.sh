#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
U=https://github.com/o/r/pull/7
file() { top
  row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' "$1"
  row R2 ${C}2 T2 '' '' reviewer 'fixed def5678' 'added the test' "$2"; }
fix_is() {
  [ "$(cat "$d/err")" = "$2" ] || { printf 'FAIL %s Fix text: stderr:\n%s\nwant:\n%s\n' "$1" "$(cat "$d/err")" "$2"; fail=1; }
}

file '' '' > "$d/r.md"; : > "$log"
export FAKE_GH_FAIL="resolve T1"
check "resolve call fails" 3 "R1: $U#discussion_r1" "reply T1 Fixed in abc1234: renamed the flag" "$(file "$U#discussion_r1" '')"
fix_is "resolve call fails" "$d/r.md: R1 got its reply but thread T1 was not resolved: gh: HTTP 502 Bad Gateway. Fix: run pr resolve T1, then run pr post again."

file '' '' > "$d/r.md"; : > "$log"
export FAKE_GH_FAIL="reply T1"
check "reply call fails" 3 "" "" "$(file '' '')"
fix_is "reply call fails" "$d/r.md: R1 was not posted, reply failed: gh: HTTP 502 Bad Gateway. Fix: check gh auth status, then run pr post again."

unset FAKE_GH_FAIL
check "posted again with gh working" 0 "R1: $U#discussion_r1
R2: $U#discussion_r3" "reply T1 Fixed in abc1234: renamed the flag
resolve T1
reply T2 Fixed in def5678: added the test
resolve T2" "$(file "$U#discussion_r1" "$U#discussion_r3")"
exit $fail
