#!/usr/bin/env bash
# US-1.AC1: pr post answers each settled item once, resolves only fixed threads, skips blocked ones, writes the reply urls back.
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
{ top
  row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' ''
  row R2 ${C}2 T2 '' '' reviewer 'answered' 'it caches the token' ''
  row R3 ${C}3 T3 '' '' you 'declined' 'kept, the old name is public' ''
  row R4 ${C}4 T4 '' '' fable 'blocked: no' 'not posted' ''
  row R5 '' '' "$RV" 2 reviewer 'fixed def5678' 'added the missing test' ''
  row R6 '' '' "$RV" 5 fable 'blocked: no' 'not posted' ''
} > "$d/r.md"
U=https://github.com/o/r/pull/7
want_file=$({ top
  row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' "$U#discussion_r1"
  row R2 ${C}2 T2 '' '' reviewer 'answered' 'it caches the token' "$U#discussion_r3"
  row R3 ${C}3 T3 '' '' you 'declined' 'kept, the old name is public' "$U#discussion_r4"
  row R4 ${C}4 T4 '' '' fable 'blocked: no' 'not posted' ''
  row R5 '' '' "$RV" 2 reviewer 'fixed def5678' 'added the missing test' "$U#issuecomment-5"
  row R6 '' '' "$RV" 5 fable 'blocked: no' 'not posted' ''
})
check "settled items posted once" 0 "R1: $U#discussion_r1
R2: $U#discussion_r3
R3: $U#discussion_r4
R5: $U#issuecomment-5" "reply T1 Fixed in abc1234: renamed the flag
resolve T1
reply T2 it caches the token
reply T3 kept, the old name is public
comment 7 **2.** Fixed in def5678: added the missing test" "$want_file"
exit $fail
