#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-fixture.sh"
unset SUITE_LOCK_LIMIT_SECONDS
o=$d/ctl; mkdir -p "$o" "$d/tmp"
export HOME=$d TMPDIR=$d/tmp D=$d
trap 'kill -9 $(cat "$o"/*.pid 2> /dev/null) 2> /dev/null; rm -rf "$d"' EXIT

cat > "$d/hold.sh" <<'EOS'
case $PWD in */clean) name=clean ;; *) name=${PWD#"$D"/}; name=${name//\//-} ;; esac
echo $$ > "$D/ctl/$name.hold.pid"
echo "start $name" >> "$D/ctl/events"
for ((n = 0; n < 600; n++)); do [ -f "$D/ctl/$name.go" ] && break; sleep 0.1; done
echo "end $name" >> "$D/ctl/events"
exit "$(cat "$D/ctl/$name.go")"
EOS
held() { repo "$1"; save "$1"; } # held <dir>: a repo whose runs are held open by hold.sh until let_go
run() { # run <name> <folder> <command...>: in the background
  local name=$1 dir=$2; shift 2
  rm -f "$o/$name".*
  (cd "$dir" && { "$@" > "$o/$name.out" 2>&1 & echo $! > "$o/$name.pid"; wait $!; echo $? > "$o/$name.rc"; }) 2> /dev/null &
}
suite() { run "${1//\//-}" "$d/$1" "$s/suite" --cmd "bash $d/hold.sh"; }
lanes() { rm -f "$o"/clean.*; run lanes "$d/$1" "$s/review-lanes" --cmd "bash $d/hold.sh" HEAD; }
let_go() { echo "${2:-0}" > "$o/$1.tmp"; mv "$o/$1.tmp" "$o/$1.go"; }
soon() { # soon <seconds> <command...>
  local n=$(($1 * 10)); shift
  until "$@" 2> /dev/null; do [ $((n--)) -gt 0 ] || return 1; sleep 0.1; done
}
started() { soon "${2:-10}" grep -qx "start $1" "$o/events" || bad "$1 did not start its Test command: $(cat "$o"/*.out)"; }
waits() { soon 10 grep -q '^WAIT suite: ' "$o/$1.out" || bad "$1 printed no WAIT line"; }
exits() { soon 15 test -s "$o/$1.rc"; same "$1 exit code" "$(cat "$o/$1.rc" 2> /dev/null)" "$2"; }
events() { same "$1" "$(tr '\n' ' ' < "$o/events")" "$2 "; : > "$o/events"; }
now() { date '+%Y-%m-%d %H:%M:%S'; }
since() { # since <run> <text before the time> <text after it>: the line names the holder's start, between $t0 and $t1
  local line at
  line=$(grep -F "$2" "$o/$1.out"); at=${line#"$2"}; at=${at%"$3"}
  [ "$line" = "$2$at$3" ] && [[ ! $at < $t0 && ! $at > $t1 ]] || bad "$1: want '$2<$t0 to $t1>$3', got: $(cat "$o/$1.out")"
}
gave_up() { # gave_up <run> <holder's folder> <limit>
  exits "$1" 2
  since "$1" "ERROR suite: waited $3 for the full run in $2 started " "; it is still going."
  same "$1: line after the ERROR" "$(tail -n 1 "$o/$1.out")" "Fix: look at that run (it may be stuck) and end it yourself if so; this script never stops another session's run. Then run this again."
}

held "$d/r1"; for w in w1 w2 w3; do git -C "$d/r1" worktree add -q -b $w "$d/$w"; done
log=$d/r1/.git/suite-runs.tsv
t0=$(now); suite w1; started w1; t1=$(now)
suite r1; waits r1; sleep 1.5
let_go w1 1; exits w1 1; let_go r1 5; exits r1 5
events "one run at a time per repo" "start w1 end w1 start r1 end r1"
since r1 "WAIT suite: a full run of this repo is going in $d/w1 since " "; this run starts when it ends."
IFS=$'\t' read -r start _ waited _ <<<"$(sed -n 2p "$log")"
[ "$waited" -ge 1 ] && [ "$waited" -le 15 ] && [[ ! $start < $(cut -f2 "$log" | head -1) ]] || bad "record of a run that waited: $(cat "$log")"
suite r1; let_go r1; exits r1 0
same "a free turn prints no WAIT line" "$(cat "$o/r1.out")" ""; : > "$o/events"

for r in a b; do
  held "$d/$r/same"; echo "Test command: bash $d/hold.sh" > "$d/$r/same/index.md"
  run "$r-same" "$d" "$s/suite" "$d/$r/same/index.md"; started "$r-same" 3
done
same "another repo with the same folder name does not wait, started from outside both" "$(cat "$o/b-same.out")" ""
let_go a-same; let_go b-same; exits a-same 0; exits b-same 0; : > "$o/events"

suite r1; started r1; suite w1; waits w1
kill -9 $(cat "$o/r1.pid" "$o/r1.hold.pid"); started w1 6; let_go w1; exits w1 0; : > "$o/events"

t0=$(now); suite r1; started r1; t1=$(now); n=$(wc -l < "$log")
SUITE_LOCK_LIMIT_SECONDS=2 suite w1; gave_up w1 "$d/r1" "2 seconds"
SUITE_LOCK_LIMIT_SECONDS=2 lanes w1; gave_up lanes "$d/r1" "2 seconds"
(
  sleep() { echo "$SECONDS" >> "$D/ctl/sleeps"; SECONDS=$((SECONDS + 600)); command sleep 0.1; }
  export -f sleep; suite w2
)
gave_up w2 "$d/r1" "60 minutes"
last=$(sort -n "$o/sleeps" | tail -n 1)
[ "$last" -ge 3000 ] && [ "$last" -lt 3600 ] || bad "the default limit is not 60 minutes: last wait began at $last s"
same "a run that gave up leaves no record" "$(wc -l < "$log")" "$n"
events "runs that gave up never start, the holder goes on" "start r1"
kill -0 "$(cat "$o/r1.pid")" || bad "the holder was stopped"

lanes w1; waits lanes; sleep 1.5; let_go r1; started clean
suite w2; waits w2; sleep 1.5; let_go clean 1; started w1
suite w3; waits w3; sleep 1.5; let_go w1; exits lanes 1
same "review-lanes holds the turn from the clean lane to the end of the full lane" "$(head -n 5 "$o/events" | tr "\n" " ")" "end r1 start clean end clean start w1 end w1 "
let_go w2; let_go w3; exits w2 0; exits w3 0

command sleep 60 & other=$!; echo $other > "$o/other.pid"
(. "$s/suite-lock.sh"; suite_lock_take "$d/r1" && echo $other > "$suite_lock_dir/pid" && suite_lock_release) || bad "a run could not take the free turn"
(. "$s/suite-lock.sh"; SUITE_LOCK_LIMIT_SECONDS=0 suite_lock_take "$d/r1" > /dev/null) && bad "a run gave back a turn another live run had taken over"

exit $fail
