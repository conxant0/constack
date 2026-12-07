#!/usr/bin/env bash
# check-affected-fold-test.sh: only What this does, How it works and What I need from you show outside the Details fold.
set -u
t=$(cd "$(dirname "$0")" && pwd); c=$t/../check-affected
. "$t/lib-body.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
out_fix='shows outside the Details fold. Fix: move it into the <details><summary>Details</summary> fold; only What this does, How it works and What I need from you stay visible.'

{ visible; fold; } > "$d/good.md"
expect "three sections and one fold" 0 "" "$d/good.md"

{ printf '> Staging-only: needs the staging database.\n'; visible; fold; } > "$d/banner.md"
expect "staging banner on top" 0 "" "$d/banner.md"

visible > "$d/nofold.md"
out=$("$c" "$d/nofold.md" 2>&1); rc=$?
want="$d/nofold.md: no <details><summary>Details</summary> fold. Fix: put everything except What this does, How it works and What I need from you in one <details><summary>Details</summary> fold."
if [ "$rc" != 1 ] || ! printf '%s\n' "$out" | grep -qxF -- "$want"; then
  printf 'FAIL no Details fold: exit %s, got:\n%s\nwant a line (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1
fi

outside() { # outside <name> <line> <line number> <body file>
  expect "$1" 1 "$4:$3: \"$2\" $out_fix" "$4"
}
n=0
for l in '## Evidence' '**Size:** source +1 -0.' '| CSV export | nothing | ran it |' '<details><summary>Tests</summary>12 passed</details>'; do
  n=$((n + 1)); { visible; printf '%s\n' "$l"; fold; } > "$d/extra$n.md"
  outside "outside: $l" "$l" 14 "$d/extra$n.md"
done

{ printf 'Hello reviewer.\n'; visible; fold; } > "$d/before.md"
outside "line before What this does" 'Hello reviewer.' 1 "$d/before.md"

{ visible; fold; printf 'Thanks!\n'; } > "$d/after.md"
outside "line after the fold" 'Thanks!' "$(wc -l < "$d/after.md" | tr -d ' ')" "$d/after.md"

[ $fail = 0 ] && echo "OK check-affected-fold-test"; exit $fail
