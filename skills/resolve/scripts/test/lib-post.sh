# Shared setup for the `pr post` tests: a fake gh that records each call, and a resolve file builder.
pr=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pr
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
mkdir -p "$d/bin"; log=$d/gh.log; : > "$log"
cat > "$d/bin/gh" <<'GH'
#!/usr/bin/env bash
log=$FAKE_GH_LOG; n=$(( $(wc -l < "$log") + 1 )); all="$*"; id=; body=
for a in "$@"; do case $a in id=*) id=${a#id=} ;; body=*) body=${a#body=} ;; esac; done
body=${body//$'\n'/\\n}
case $all in
  *addPullRequestReviewThreadReply*) echo "reply $id $body" >> "$log"; echo "https://github.com/o/r/pull/7#discussion_r$n" ;;
  *resolveReviewThread*) echo "resolve $id" >> "$log"; echo true ;;
  *issues/*/comments*) p=${all#*issues/}; p=${p%%/comments*}; echo "comment $p $body" >> "$log"; echo "https://github.com/o/r/pull/7#issuecomment-$n" ;;
  *) echo "unexpected $all" >> "$log"; exit 9 ;;
esac
GH
chmod +x "$d/bin/gh"
export PATH="$d/bin:$PATH" FAKE_GH_LOG=$log
fail=0
RV=https://github.com/o/r/pull/7#pullrequestreview-100
# top: the summary and the plan table that sit above the item table in a resolve file
top() {
  printf '# PR 7 resolve file\n\nSummary: four threads and one review.\n\n'
  printf '| R# | decision | by | size | what changes |\n|---|---|---|---|---|\n| R1 | rename | reviewer | small | pr |\n\n'
  printf '| R# | comment url | thread id | review url | item # | ask | class | size | decision | decided by | outcome | reply text | reply url |\n'
  printf '|---|---|---|---|---|---|---|---|---|---|---|---|---|\n'
}
# row <R#> <comment url> <thread id> <review url> <item #> <decided by> <outcome> <reply text> <reply url>
row() { printf '| %s | %s | %s | %s | %s | an ask | directive | small | a decision | %s | %s | %s | %s |\n' "$@"; }
# check <name> <want exit> <want stdout> <want gh log> <want file> : runs pr post 7 on $d/r.md
check() {
  local out rc
  out=$("$pr" post 7 "$d/r.md" 2>"$d/err"); rc=$?
  [ "$rc" = "$2" ] || { echo "FAIL $1: exit $rc, want $2; stderr: $(cat "$d/err")"; fail=1; }
  [ "$out" = "$3" ] || { printf 'FAIL %s: stdout:\n%s\nwant:\n%s\n' "$1" "$out" "$3"; fail=1; }
  [ "$(cat "$log")" = "$4" ] || { printf 'FAIL %s: gh calls:\n%s\nwant:\n%s\n' "$1" "$(cat "$log")" "$4"; fail=1; }
  [ "$(cat "$d/r.md")" = "$5" ] || { printf 'FAIL %s: resolve file:\n%s\nwant:\n%s\n' "$1" "$(cat "$d/r.md")" "$5"; fail=1; }
}
