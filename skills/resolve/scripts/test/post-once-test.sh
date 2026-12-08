#!/usr/bin/env bash
# US-1.AC2: pr post sends nothing for a row that already has a reply url, and a review's new item gets a comment of its own.
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
U=https://github.com/o/r/pull/7
all_posted=$({ top
  row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' "$U#discussion_r1"
  row R2 ${C}2 T2 '' '' reviewer 'answered' 'it caches the token' "$U#discussion_r3"
  row R3 ${C}3 T3 '' '' you 'declined' 'kept, the old name is public' "$U#discussion_r4"
  row R5 '' '' "$RV" 2 reviewer 'fixed def5678' 'added the missing test' "$U#issuecomment-5"
})
printf '%s\n' "$all_posted" > "$d/r.md"
check "posted again sends nothing" 0 "" "" "$all_posted"

{ top
  row R5 '' '' "$RV" 2 reviewer 'fixed def5678' 'added the missing test' "$U#issuecomment-5"
  row R6 '' '' "$RV" 5 reviewer 'fixed 9abcdef' 'checked the empty list' ''
} > "$d/r.md"
want_file=$({ top
  row R5 '' '' "$RV" 2 reviewer 'fixed def5678' 'added the missing test' "$U#issuecomment-5"
  row R6 '' '' "$RV" 5 reviewer 'fixed 9abcdef' 'checked the empty list' "$U#issuecomment-1"
})
check "new review item posted alone" 0 "R6: $U#issuecomment-1" "comment 7 **5.** Fixed in 9abcdef: checked the empty list" "$want_file"
exit $fail
