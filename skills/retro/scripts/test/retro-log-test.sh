#!/usr/bin/env bash
set -u
. "$(dirname "$0")/../../../direct/scripts/test/lib-fixture.sh"
retro_log=$(cd "$(dirname "$0")/.." && pwd)/retro-log
export CLAUDE_CONFIG_DIR=$d/cfg
wt=$d/work/feat proj=$d/cfg/projects sid=11111111-2222-3333-4444-555555555555
enc() { printf '%s' "$1" | sed 's/[^A-Za-z0-9]/-/g'; }
main=$proj/$(enc "$wt") log=$proj/$(enc "$wt")/$sid.jsonl

fresh() { rm -rf "$d/cfg"; mkdir -p "$main"; n=0; }
row() { # row <JSON fields after the timestamp>...: one log row each, a second apart
  local r; for r in "$@"; do n=$((n + 1)); printf '{"timestamp":"2026-01-01T00:00:%02dZ",%s}\n' $n "$r" >> "$log"; done
}
said() { printf '"type":"user",%s"message":{"role":"user","content":"%s"}' "${2:-}" "$1"; }
failed() { printf '"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t","is_error":true,"content":"%s"}]}' "$1"; }
queued() { printf '"type":"attachment","attachment":{"type":"queued_command","prompt":"%s","origin":{"kind":"%s"}}' "$1" "$2"; }
typed() { local m; for m in "$@"; do row "$(said "$m")"; done; }
section() { "$retro_log" "$wt" 2>&1 | awk -v h="## $1" '/^## /{on=($0==h); next} on'; }
errors() { same "$1" "$(section "Repeated errors")" "$2"; }
messages() { same "$1" "$(section "Typed messages")" "$2"; }

fresh; row "$(failed "worktree agent-a1c refused, exit 1")" "$(failed "only once here")"
for other in "$main/$sid/subagents/agent-x" "$proj/$(enc "/tmp/claude-1000/$(enc "$wt")/$sid/scratchpad/manual")/s" "$proj/$(enc "$d/work/other")/o"; do
  mkdir -p "$(dirname "$other")"; log=$other.jsonl row "$(failed "worktree agent-b2d refused, exit 2")"
done
errors "one error counted across the session, its helpers and its scratchpad, ids stripped" "3x worktree agent- refused, exit"

fresh
for w in alpha beta gamma delta epsilon zeta zeta; do row "$(failed "$w broke")" "$(failed "$w broke")"; done
same "top five errors, most frequent first" "$(section "Repeated errors" | sed -n '1p;$=')" $'4x zeta broke\n5'

fresh; typed "go" "go" "<task-notification>helper done</task-notification>" "do the check" "do the check!" "Do the check" "ship it"
mkdir -p "$main/$sid/subagents"; log=$main/$sid/subagents/agent-x.jsonl typed "helper prompt: build P1"
messages "repeats printed once with their count" $'2x go\n3x do the check\nship it'

fresh; typed "?" "!!!" "はい" "いいえ" "はい。"
messages "messages without latin letters kept apart" $'?\n!!!\n2x はい\nいいえ'

fresh; typed "start"
row "$(queued "do the check" human)" "$(queued "helper report" peer)" "$(queued "task finished" task-notification)"
typed "ship it"
messages "queued human message in time order" $'start\ndo the check\nship it'

fresh; typed '\n\n<pasted_content id=\"7ee0\">Sam: hi</pasted_content id=\"7ee0\">\n\ndo the check' '<pasted_content id=\"8ff1\">mount</pasted_content id=\"8ff1\">'
messages "paste-led messages printed as stored" '<pasted_content id="7ee0">Sam: hi</pasted_content id="7ee0">

do the check
<pasted_content id="8ff1">mount</pasted_content id="8ff1">'

fresh; typed "<command-name>/steward</command-name><command-args>483</command-args>" "<command-name>/clear</command-name><command-args></command-args>"
row "$(said "This session is being continued from a previous conversation." '"isCompactSummary":true,')" \
  "$(said "yes, approve as written" '"entrypoint":"sdk-cli","turnOrigin":"sdk",')" \
  "$(said "check the deploy" '"entrypoint":"cli","turnOrigin":"scheduled",')"
messages "summaries, script-run prompts and scheduled wakeups skipped" $'/steward 483\n/clear'

fresh; row "$(failed "worktree agent-a1c refused, exit 1")"
printf '123\n["a"]\n{"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t","is_error":true,"content":null}]}}\n' >> "$log"
row "$(failed "worktree agent-b2d refused, exit 2")"; typed "go"
errors "odd rows skipped, errors" "2x worktree agent- refused, exit"
messages "odd rows skipped, messages" "go"

expect "no logs for this feature beside other features" 0 "no logs on this machine" "$retro_log" "$d/work/none"
rm -rf "$d/cfg"; expect "no logs at all" 0 "no logs on this machine" "$retro_log" "$d/work/none"

exit $fail
