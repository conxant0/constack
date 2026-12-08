#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
U=https://github.com/o/r/pull/7
file() { top
  row R1 ${C}1 T1 '' '' "$1" "$2" "$3" "$4"
  row R2 ${C}2 T1 '' '' reviewer 'fixed def5678' 'added the test' "$5"; }

file you declined 'kept, the old name is public' '' '' > "$d/r.md"; : > "$log"
check "(a) declined by you, not posted" 0 "R1: $U#discussion_r1
R2: $U#discussion_r2" "reply T1 kept, the old name is public
reply T1 Fixed in def5678: added the test" "$(file you declined 'kept, the old name is public' "$U#discussion_r1" "$U#discussion_r2")"

file fable 'blocked: no' 'not posted' '' '' > "$d/r.md"; : > "$log"
check "(b) blocked: no" 0 "R2: $U#discussion_r1" "reply T1 Fixed in def5678: added the test" \
  "$(file fable 'blocked: no' 'not posted' '' "$U#discussion_r1")"

file you declined 'kept' "$U#discussion_r0" '' > "$d/r.md"; : > "$log"
check "(c) declined by you, already posted" 0 "R2: $U#discussion_r1" "reply T1 Fixed in def5678: added the test" \
  "$(file you declined 'kept' "$U#discussion_r0" "$U#discussion_r1")"

file reviewer todo '' '' '' > "$d/r.md"; : > "$log"
check "(d) todo" 0 "R2: $U#discussion_r1" "reply T1 Fixed in def5678: added the test" \
  "$(file reviewer todo '' '' "$U#discussion_r1")"

file reviewer 'fixed abc1234' 'renamed the flag' '' '' > "$d/r.md"; : > "$log"
check "both fixed, neither posted" 0 "R1: $U#discussion_r1
R2: $U#discussion_r2" "reply T1 Fixed in abc1234: renamed the flag
reply T1 Fixed in def5678: added the test
resolve T1" "$(file reviewer 'fixed abc1234' 'renamed the flag' "$U#discussion_r1" "$U#discussion_r2")"

file reviewer 'fixed abc1234' 'renamed the flag' "$U#discussion_r0" '' > "$d/r.md"; : > "$log"
check "both fixed, first already posted" 0 "R2: $U#discussion_r1" "reply T1 Fixed in def5678: added the test
resolve T1" "$(file reviewer 'fixed abc1234' 'renamed the flag' "$U#discussion_r0" "$U#discussion_r1")"
exit $fail
