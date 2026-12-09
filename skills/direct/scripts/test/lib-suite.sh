suite_bin=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/suite

suite_repo() {
  mkdir -p "$1/docs/work/f"
  git -C "$1" init -q
  git -C "$1" config user.email t@t
  git -C "$1" config user.name t
  cat > "$1/hold.sh" <<'EOF'
c=$1/$(basename "$(pwd)") n=0
echo $$ > "$c.pid"
date +%s > "$c.start"
while [ ! -f "$c.go" ]; do
  [ -d "$1" ] && [ $n -lt 1200 ] || exit 3
  sleep 0.1; n=$((n + 1))
done
date +%s > "$c.end"
exit "$(cat "$c.go")"
EOF
  printf 'Test command: `bash hold.sh %q`\n' "$SUITE_CTL" > "$1/docs/work/f/index.md"
  git -C "$1" add -A
  git -C "$1" commit -qm init
  git -C "$1" worktree add -q -b wt "$2"
}

suite_end() {
  local c; c=$SUITE_CTL/$(basename "$1")
  echo "${2:-0}" > "$c.go.tmp" && mv "$c.go.tmp" "$c.go"
}

suite_start() {
  local c; c=$SUITE_CTL/$(basename "$1")
  rm -f "$c".*
  [ $# -lt 2 ] || suite_end "$1" "$2"
  ( "$suite_bin" "$1/docs/work/f/index.md" > "$c.out" 2> "$c.err" & echo $! > "$c.spid"; wait $!; echo $? > "$c.rc" ) > /dev/null 2>&1 &
}

suite_wait() {
  local n=$(($1 * 10)); shift
  until "$@" 2> /dev/null; do
    [ $n -gt 0 ] || return 1
    n=$((n - 1)); sleep 0.1
  done
}

suite_holding() {
  suite_wait 10 test -s "$SUITE_CTL/$(basename "$1").start"
}

suite_rc() {
  local c; c=$SUITE_CTL/$(basename "$1")
  suite_wait 10 test -s "$c.rc" && cat "$c.rc"
}

suite_kill() {
  local c; c=$SUITE_CTL/$(basename "$1")
  kill -9 $(cat "$c.spid" "$c.pid" 2> /dev/null) 2> /dev/null
}

suite_kill_all() {
  local s
  for s in "$SUITE_CTL"/*.spid; do
    [ -f "$s" ] && [ ! -s "${s%.spid}.rc" ] && kill -9 $(cat "$s" "${s%.spid}.pid" 2> /dev/null) 2> /dev/null
  done
  return 0
}

suite_run_log() {
  echo "$(cd "$1" && cd "$(git rev-parse --git-common-dir)" && pwd -P)/suite-runs.tsv"
}

suite_log_lines() {
  if [ -f "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi
}
