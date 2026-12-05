# suite-lock.sh: source it. One full run per repo at a time: every worktree sharing one git common dir shares the turn,
# a folder suite-lock in that dir holding the holder's pid, top folder and start time.
#   suite_lock_take <folder inside a worktree>: wait for the turn of that folder's repo and take it.
#   suite_lock_release: give the turn back if this process holds it.
#   suite_test_command <index.md>: set root (top folder of the worktree holding the index) and cmd (its first
#     "Test command:" line, backticks stripped); on a bad index print the ERROR line and return 2.
suite_test_command() {
  local after
  root=$(git -C "$(dirname "$1")" rev-parse --show-toplevel 2> /dev/null) || {
    echo "ERROR $1: not inside a git repo. Fix: pass the index.md of the branch under review."
    return 2
  }
  cmd=$(sed -n 's/^Test command:[[:space:]]*//p' "$1" | head -1)
  case $cmd in
    '`'*'`'*[![:space:]]*)
      after=${cmd#?}; after=${after#*'`'}
      case $after in *[![:space:]]*)
        echo "ERROR $1: the \"Test command:\" line has text after the closing backtick. Fix: keep only the command on that line."
        return 2 ;;
      esac ;;
  esac
  cmd=$(printf '%s' "$cmd" | tr -d '`')
  if [ -z "$cmd" ]; then
    echo "ERROR $1: no \"Test command:\" line. Fix: add the full suite command to the index (skills/direct/assets/index-template.md)."
    return 2
  fi
}

suite_lock_take() {
  local common top lock pid holder at said= span start=$SECONDS limit=${SUITE_LOCK_LIMIT_SECONDS:-3600}
  common=$(cd "$1" 2> /dev/null && cd "$(git rev-parse --git-common-dir 2> /dev/null)" && pwd -P) &&
    top=$(git -C "$1" rev-parse --show-toplevel 2> /dev/null) || {
    echo "ERROR suite: $1 is not inside a git worktree. Fix: pass a folder inside a worktree of the repo whose full run this is."
    return 2
  }
  lock=$common/suite-lock
  until mkdir "$lock" 2> /dev/null; do
    pid=$(cat "$lock/pid" 2> /dev/null)
    case $pid in
      '' | *[!0-9]*) ;;
      *) kill -0 "$pid" 2> /dev/null || { rm -rf "$lock"; continue; } ;;
    esac
    holder=$(cat "$lock/top" 2> /dev/null) at=$(cat "$lock/since" 2> /dev/null)
    if [ -z "$said" ] && [ -n "$holder" ] && [ -n "$at" ]; then
      echo "WAIT suite: a full run of this repo is going in $holder since $at; this run starts when it ends."
      said=1
    fi
    if [ $((SECONDS - start)) -ge "$limit" ]; then
      span="$limit seconds"
      [ $((limit % 60)) != 0 ] || span="$((limit / 60)) minutes"
      echo "ERROR suite: waited $span for the full run in $holder started $at; it is still going."
      echo "Fix: look at that run (it may be stuck) and end it yourself if so; this script never stops another session's run. Then run this again."
      return 2
    fi
    sleep 1
  done
  echo $$ > "$lock/pid"
  echo "$top" > "$lock/top"
  date '+%Y-%m-%d %H:%M:%S' > "$lock/since"
  suite_lock_dir=$lock
}

suite_lock_release() {
  [ -n "${suite_lock_dir:-}" ] || return 0
  [ "$(cat "$suite_lock_dir/pid" 2> /dev/null)" != $$ ] || rm -rf "$suite_lock_dir"
  suite_lock_dir=
}
