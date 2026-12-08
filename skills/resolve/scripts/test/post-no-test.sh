#!/usr/bin/env bash
# US-1.AC3: pr post refuses a no the owner has not approved and sends nothing at all.
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
{ top
  row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' ''
  row R2 ${C}2 T2 '' '' fable 'declined' 'kept, the old name is public' ''
} > "$d/r.md"
before=$(cat "$d/r.md")
check "unapproved no sends nothing" 1 "" "" "$before"
want="$d/r.md: R2 is declined but decided by fable, not you. Fix: run /unblock $d/r.md, approve or overturn it, then run /resolve again."
[ "$(cat "$d/err")" = "$want" ] || { printf 'FAIL unapproved no Fix text: stderr:\n%s\nwant:\n%s\n' "$(cat "$d/err")" "$want"; fail=1; }
exit $fail
