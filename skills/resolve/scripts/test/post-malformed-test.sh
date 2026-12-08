#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
cells_fix() { echo "$d/r.md: R2 has $1 cells, the header has 13. Fix: rewrite that row with one cell per header column and no | inside a cell, then run pr post again."; }
num_fix() { echo "$d/r.md: R2 has item # '$1', not a whole number. Fix: set it to the item's number in the reviewer's list (for a bulleted point, its position counted from 1), then run pr post again."; }
refused() { # refused <name> <want stderr> <rows after the header...>
  local name=$1 want=$2; shift 2
  { top; printf '%s\n' "$@"; } > "$d/r.md"
  : > "$log"
  check "$name" 2 "" "" "$(cat "$d/r.md")"
  [ "$(cat "$d/err")" = "$want" ] || { printf 'FAIL %s Fix text: stderr:\n%s\nwant:\n%s\n' "$name" "$(cat "$d/err")" "$want"; fail=1; }
}
R1=$(row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' '')
PIPE="| R2 | ${C}2 | T2 |  |  | a \\|\\| b | directive | small | a decision | reviewer | answered | it short-circuits |  |"
SHORT="| R2 | ${C}2 | T2 |  |  | an ask | directive | small | a decision | reviewer | answered | it caches the token |"
body() { row R2 '' '' "$RV" "$1" reviewer 'fixed def5678' 'added the missing test' ''; }
NO=$(row R3 ${C}3 T3 '' '' fable 'declined' 'kept, the old name is public' '')

refused "pipe in a cell" "$(cells_fix 15)" "$R1" "$PIPE"
refused "row missing its last cell" "$(cells_fix 12)" "$R1" "$SHORT"
for v in '' '2.' '1a'; do
  refused "item # '$v'" "$(num_fix "$v")" "$R1" "$(body "$v")"
done
refused "unapproved no above a malformed row" "$(cells_fix 15)" "$R1" "$NO" "$PIPE"
refused "unapproved no above a bad item #" "$(num_fix 1a)" "$R1" "$NO" "$(body 1a)"
exit $fail
