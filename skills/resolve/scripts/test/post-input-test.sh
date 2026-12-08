#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-post.sh"
C=https://github.com/o/r/pull/7#discussion_c
refused() {
  local name=$1 want=$2 out rc; shift 2
  before=$(cat "$d/r.md"); : > "$log"
  out=$("$pr" post "$@" 2>"$d/err"); rc=$?
  [ "$rc" = 2 ] || { echo "FAIL $name: exit $rc, want 2; stderr: $(cat "$d/err")"; fail=1; }
  [ -z "$out" ] || { echo "FAIL $name: stdout: $out, want nothing"; fail=1; }
  [ ! -s "$log" ] || { echo "FAIL $name: gh calls: $(cat "$log"), want none"; fail=1; }
  [ "$(cat "$d/r.md")" = "$before" ] || { echo "FAIL $name: resolve file changed"; fail=1; }
  [ "$(cat "$d/err")" = "$want" ] || { printf 'FAIL %s Fix text: stderr:\n%s\nwant:\n%s\n' "$name" "$(cat "$d/err")" "$want"; fail=1; }
}
{ top; row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' ''; } > "$d/r.md"
refused "PR number not a number" "pr post: need a PR number and an existing resolve file, got: x $d/r.md. Fix: run pr post <pr#> <resolve file>." x "$d/r.md"
refused "resolve file missing" "pr post: need a PR number and an existing resolve file, got: 7 $d/missing.md. Fix: run pr post <pr#> <resolve file>." 7 "$d/missing.md"

{ top | sed 's/| thread id |/| Thread ID |/; s/| reply url |/| Reply URL |/'
  row R1 ${C}1 T1 '' '' reviewer 'fixed abc1234' 'renamed the flag' ''; } > "$d/r.md"
refused "no item table" "$d/r.md: no item table (a header row with thread id and reply url). Fix: write the resolve file's item table as /resolve describes." 7 "$d/r.md"

{ printf '# PR 7 resolve file\n\n'
  printf '| R# | comment url | thread id | review url | ask | class | size | decision | decided by | outcome | reply text | reply url |\n'
  printf '|---|---|---|---|---|---|---|---|---|---|---|---|\n'
  printf '| R1 | %s1 | T1 |  | an ask | directive | small | a decision | reviewer | fixed abc1234 | renamed the flag |  |\n' "$C"; } > "$d/r.md"
refused "header has no item # column" "$d/r.md: the item table's header has no item # column. Fix: write the header row exactly as /resolve describes, then run pr post again." 7 "$d/r.md"
exit $fail
