#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
U=https://github.com/o/r/pull/7
RV2=https://github.com/o/r/pull/7#pullrequestreview-200
R1=$(row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' '')
R2=$(row R2 '' '' "$RV" 1 reviewer 'fixed def5678' 'added the missing test' '')
NO=$(row R4 ${C}4 T4 '' '' fable 'declined' 'kept, the old name is public' '')
twice="$d/r.md: R2 and R3 have the same review url and item # '1'. Fix: number every point of that review by its position counted from 1 across the whole review body, set each row's item # to its point's count, then run pr post again."
refused() {
  local name=$1; shift
  { top; printf '%s\n' "$@"; } > "$d/r.md"
  : > "$log"
  check "$name" 2 "" "" "$(cat "$d/r.md")"
  [ "$(cat "$d/err")" = "$twice" ] || { printf 'FAIL %s Fix text: stderr:\n%s\nwant:\n%s\n' "$name" "$(cat "$d/err")" "$twice"; fail=1; }
}
R3a=$(row R3 '' '' "$RV" 1 reviewer 'fixed 9876abc' 'updated the README' '')
R3b=$(row R3 '' '' "$RV" 1 reviewer 'fixed 9876abc' 'updated the README' "$U#issuecomment-9")
R3c=$(row R3 '' '' "$RV" 1 fable 'blocked: no' 'not posted' '')
refused "second fixed item # 1" "$R1" "$R2" "$R3a"
refused "item # 1 already posted" "$R1" "$R2" "$R3b"
refused "item # 1 blocked" "$R1" "$R2" "$R3c"
refused "unapproved no and item # used twice" "$R1" "$R2" "$R3a" "$NO"

file() { top
  row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' "$1"
  row R2 '' '' "$RV" 1 reviewer 'fixed def5678' 'added the missing test' "$2"
  row R3 '' '' "$RV2" 1 reviewer 'fixed 9876abc' 'updated the README' "$3"; }
file '' '' '' > "$d/r.md"; : > "$log"
check "item # 1 in two reviews" 0 "R1: $U#discussion_r1
R2: $U#issuecomment-3
R3: $U#issuecomment-4" "reply T1 Fixed in abc1234: renamed the flag
resolve T1
comment 7 **1.** Fixed in def5678: added the missing test
comment 7 **1.** Fixed in 9876abc: updated the README" "$(file "$U#discussion_r1" "$U#issuecomment-3" "$U#issuecomment-4")"
exit $fail
