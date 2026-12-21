suite_test_command() {
  local after
  if [ "${1:-}" = --cmd ]; then
    cmd=${2:-}
    root=$(git rev-parse --show-toplevel 2> /dev/null) || {
      echo "ERROR suite: not inside a git repo. Fix: run from inside the repo worktree."
      return 2
    }
    [ -n "$cmd" ] || {
      echo "ERROR suite: empty command after --cmd. Fix: pass --cmd \"<test command>\"."
      return 2
    }
    return 0
  fi
  root=$(git -C "$(dirname "$1")" rev-parse --show-toplevel 2> /dev/null) || {
    echo "ERROR $1: not inside a git repo. Fix: pass the index.md of the branch under review, or --cmd \"<test command>\"."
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
  suite_waited=0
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
    suite_waited=$((SECONDS - start))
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

suite_now() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }

suite_code_state() {
  local dirty=no
  [ -z "$(git -C "$1" status --porcelain 2> /dev/null)" ] || dirty=yes
  printf '%s\tdirty: %s' "$(git -C "$1" rev-parse -q --verify HEAD 2> /dev/null || echo none)" "$dirty"
}

suite_record() {
  local log
  case $1$8 in *$'\t'* | *$'\r'* | *$'\n'*) return 0 ;; esac
  log=$(cd "$1" 2> /dev/null && cd "$(git rev-parse --git-common-dir 2> /dev/null)" && pwd -P)/suite-runs.tsv
  { printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$3" "$4" "$5" "$2" "$6" "$7" "$1" "$8" >> "$log"; } 2> /dev/null ||
    echo "WARN suite: the run record was not written to $log. Fix: make $log a file you can write (move away what is in its place); the next full run then leaves its record."
}

suite_clean_reusable() {
  local log head rows rec_sha rec_rc rec_end diff st
  st=$(git -C "$1" status --porcelain 2> /dev/null) && [ -z "$st" ] || return 1
  log=$(cd "$1" 2> /dev/null && cd "$(git rev-parse --git-common-dir 2> /dev/null)" && pwd -P)/suite-runs.tsv
  [ -f "$log" ] && [ -r "$log" ] || return 1
  head=$(git -C "$1" rev-parse -q --verify HEAD 2> /dev/null) || return 1
  rows=$(SUITE_CMD="$2" awk '
    BEGIN { FS = "\t"; cmd = ENVIRON["SUITE_CMD"] }
    NF == 9 && $2 != "" && $4 == "clean-checkout" && length($5) >= 40 && length($5) <= 64 && $5 ~ /^[0-9a-f]+$/ && $6 == "dirty: no" && $7 ~ /^[0-9]+$/ && $9 == cmd {
      n++; sha[n] = $5; rc[n] = $7; end[n] = $2
    }
    END {
      for (i = n; i >= 1; i--) {
        s = sha[i]
        if (s in seen) continue
        seen[s] = 1
        print s "\t" rc[i] "\t" end[i]
      }
    }' "$log")
  [ -n "$rows" ] || return 1
  while IFS=$'\t' read -r rec_sha rec_rc rec_end; do
    [ -n "$rec_sha" ] || continue
    if [ "$rec_sha" != "$head" ]; then
      git -C "$1" merge-base --is-ancestor "$rec_sha" "$head" 2> /dev/null || continue
      diff=$(git -C "$1" -c core.quotePath=false diff --no-renames --ignore-submodules=none --name-only "$rec_sha" "$head" -- 2> /dev/null) || continue
      [ -z "$(printf '%s\n' "$diff" | grep -vE '^(docs/work/|$)')" ] || continue
    fi
    if [ "$rec_rc" = 0 ]; then
      suite_reused_sha=$rec_sha
      suite_reused_at=$rec_end
      return 0
    fi
    return 1
  done <<<"$rows"
  return 1
}
