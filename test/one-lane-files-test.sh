#!/usr/bin/env bash
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL $1"; echo "Fix: $2"; fail=1; }

b=skills/buil; b="${b}d"
for f in scripts/wf scripts/afk-loop scripts/check-red-green.sh scripts/ac-covered.sh scripts/check-mutation scripts/mutate-copy \
  scripts/review-lanes scripts/state-machine scripts/test-re.sh scripts/lint-helper-git checks.conf \
  references/decide.md references/quality-reviewer.md references/afk.md; do
  [ -f "$repo/$b/$f" ] || bad "AC2 repo: shared $b/$f is missing" "restore $b/$f where it was: other skills point at it."
done
list=$(grep -oE 'scripts/\{[^}]*\}' "$repo/install.sh" | head -n 1)
[ -n "$list" ] || bad "AC2 install.sh: no scripts/{...} chmod list found" "keep install.sh's chmod +x line listing the build folder's scripts in braces."
IFS=, read -r -a names <<<"${list#scripts/\{}"
for n in "${names[@]}"; do n=${n%\}}
  [ -f "$repo/$b/scripts/$n" ] || bad "AC2 install.sh: chmod list names $b/scripts/$n, which does not exist" "drop $n from install.sh's chmod +x list."
done

[ $fail = 0 ] && echo "OK one-lane-files-test"
exit $fail
