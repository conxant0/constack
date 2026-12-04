# lib-suite.sh: source it in a test of the suite script, or of a script that takes the same turn (suite-lock.sh).
# Set SUITE_CTL to an empty folder outside the repos first, and call suite_kill_all from the test's EXIT trap.
# A run's files are $SUITE_CTL/<name>.*, <name> being the basename of the worktree it runs in: .out and .err (the suite
# script's stdout and stderr), .spid (its pid), .rc (its exit code, once it ends), and from the fake Test command
# hold.sh: .pid (its pid), .start and .end (epoch seconds). hold.sh waits for <name>.go (at most 120 s, or until
# SUITE_CTL is gone) and exits with the code written in it.
suite_bin=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/suite

suite_repo() { # suite_repo <repo> <worktree>: new git repo <repo> plus its second worktree <worktree>, both holding docs/work/f/index.md whose Test command runs hold.sh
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

suite_end() { # suite_end <worktree> [<code>]: let the Test command in <worktree>, going or still to start, end with <code> (default 0)
  local c; c=$SUITE_CTL/$(basename "$1")
  echo "${2:-0}" > "$c.go.tmp" && mv "$c.go.tmp" "$c.go"
}

suite_start() { # suite_start <worktree> [<code>]: start the suite script on <worktree>'s index in the background (call it directly, not in $( )); with <code>, its Test command ends at once with that code
  local c; c=$SUITE_CTL/$(basename "$1")
  rm -f "$c".*
  [ $# -lt 2 ] || suite_end "$1" "$2"
  ( "$suite_bin" "$1/docs/work/f/index.md" > "$c.out" 2> "$c.err" & echo $! > "$c.spid"; wait $!; echo $? > "$c.rc" ) > /dev/null 2>&1 &
}

suite_wait() { # suite_wait <seconds> <command...>: run <command> every 0.1 s until it succeeds; return 1 if it still fails after <seconds>
  local n=$(($1 * 10)); shift
  until "$@" 2> /dev/null; do
    [ $n -gt 0 ] || return 1
    n=$((n - 1)); sleep 0.1
  done
}

suite_holding() { # suite_holding <worktree>: wait at most 10 s until the run in <worktree> holds the turn (its Test command has started)
  suite_wait 10 test -s "$SUITE_CTL/$(basename "$1").start"
}

suite_rc() { # suite_rc <worktree>: wait at most 10 s until the suite script on <worktree> exits, then print its exit code (nothing if it has not)
  local c; c=$SUITE_CTL/$(basename "$1")
  suite_wait 10 test -s "$c.rc" && cat "$c.rc"
}

suite_kill() { # suite_kill <worktree>: kill -9 the suite script on <worktree> and its Test command
  local c; c=$SUITE_CTL/$(basename "$1")
  kill -9 $(cat "$c.spid" "$c.pid" 2> /dev/null) 2> /dev/null
}

suite_kill_all() { # suite_kill_all: kill -9 every run under SUITE_CTL that has not exited
  local s
  for s in "$SUITE_CTL"/*.spid; do
    [ -f "$s" ] && [ ! -s "${s%.spid}.rc" ] && kill -9 $(cat "$s" "${s%.spid}.pid" 2> /dev/null) 2> /dev/null
  done
  return 0
}
