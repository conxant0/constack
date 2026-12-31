#!/bin/bash
# SessionStart: pull each constack checkout, sync skillshare, then warn when a checkout is not on its
# default branch or does not match origin's copy of it. Every session reads its skills from these
# folders, so either case means sessions run something other than the merged workflow. Also warns about a skill
# that is in a checkout but not installed.
# CONSTACK_REPOS: colon-separated checkouts (default ~/Developer/constack:~/Developer/constack-ff).
IFS=: read -r -a repos <<<"${CONSTACK_REPOS:-$HOME/Developer/constack:$HOME/Developer/constack-ff}"
to=; command -v timeout >/dev/null && to="timeout 12" # stock macOS has no timeout; the hook has 20s
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

for i in "${!repos[@]}"; do
  r=${repos[$i]}
  git -C "$r" rev-parse --git-dir >/dev/null 2>&1 || continue
  $to git -C "$r" pull --ff-only -q >/dev/null 2>"$tmp/$i" &
done
wait
command -v skillshare >/dev/null 2>&1 && skillshare sync -g -q >/dev/null 2>&1

plural() { [ "$1" = 1 ] && echo "1 commit" || echo "$1 commits"; }
msg=
for i in "${!repos[@]}"; do
  r=${repos[$i]}
  git -C "$r" rev-parse --git-dir >/dev/null 2>&1 || continue
  new=; for s in "$r"/skills/*/SKILL.md; do n=$(basename "$(dirname "$s")"); [ -f "$s" ] && [ ! -e "$HOME/.claude/skills/$n" ] && new="$new $n"; done
  [ -z "$new" ] || msg="$msg$r has skills that are not installed:$new. Fix: run $r/install.sh. "
  want=$(git -C "$r" symbolic-ref -q --short refs/remotes/origin/HEAD); want=${want#origin/}; want=${want:-main}
  have=$(git -C "$r" symbolic-ref -q --short HEAD) || have=
  if [ "$have" != "$want" ]; then
    msg="$msg$r is on ${have:-a detached HEAD}, not $want, so sessions run that and the startup pull never brings in $want. Fix: push or park the work on ${have:-that commit}, then git -C $r checkout $want && git -C $r pull --ff-only. Change constack in a worktree (git -C $r worktree add ../<name> -b <branch> origin/$want), never in $r. "
    continue
  fi
  git -C "$r" rev-parse -q --verify "origin/$want" >/dev/null || continue
  behind=$(git -C "$r" rev-list --count "HEAD..origin/$want") ahead=$(git -C "$r" rev-list --count "origin/$want..HEAD")
  [ "$behind" = 0 ] && [ "$ahead" = 0 ] && continue
  why=$(grep -v '^[[:space:]]*$' "$tmp/$i" 2>/dev/null | head -n 3 | tr '\n' ' ' | tr -s ' ' | cut -c1-240)
  state="$(plural "$behind") behind"; [ "$ahead" = 0 ] || state="$(plural "$ahead") ahead of"
  [ "$ahead" = 0 ] || [ "$behind" = 0 ] || state="$(plural "$ahead") ahead of and $(plural "$behind") behind"
  msg="$msg$r is $state origin/$want, so sessions do not run the merged workflow.${why:+ git said: ${why% }.} Fix: git -C $r pull --ff-only, and clear what it refuses on (move an untracked file aside, put local commits on a branch). "
done

[ -n "$msg" ] || exit 0
msg=${msg% }
jq -nc --arg m "$msg" '{systemMessage: $m, hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $m}}'
exit 0
