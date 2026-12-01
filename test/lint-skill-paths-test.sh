#!/usr/bin/env bash
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
lint=$repo/test/lint-skill-paths.sh
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
expect() {
  local out rc; out=$(bash "$lint" "$2" 2>&1); rc=$?
  [ "$rc" = "$3" ] && [ "$out" = "$4" ] || { printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$1" "$rc" "$out" "$3" "$4"; fail=1; }
}

expect "US-1.AC1 real repo" "$repo" 0 ""

h=$d/home; mkdir -p "$h/.claude/skills"
for s in "$repo"/skills/*/; do [ -f "$s/SKILL.md" ] && ln -s "${s%/}" "$h/.claude/skills/$(basename "$s")"; done
want=$(cd "$repo" && bash "$repo/skills/direct/scripts/wf" base 2>&1)
got=$(cd "$repo" && HOME=$h "$h/.claude/skills/direct/scripts/wf" base 2>&1); rc=$?
[ $rc = 0 ] && [ -n "$got" ] && [ "$got" = "$want" ] || { printf 'FAIL US-1.AC1 wf base through the installed direct skill: exit %s, got: %s\n' "$rc" "$got"; fail=1; }

unresolved=$(for s in "$h"/.claude/skills/*; do
  grep -noE '\$\{CLAUDE_SKILL_DIR\}/\.\./[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)+' "$s/SKILL.md" | while IFS=: read -r ln ref; do
    p=${ref#*/../}; p=${p%.}
    [ -e "$h/.claude/skills/$p" ] || echo "skills/$(basename "$s")/SKILL.md:$ln: $ref"
  done
done)
[ -z "$unresolved" ] || { printf 'FAIL US-1.AC1 sibling paths through the installed skills:\n%s\nFix: point each line at a file in a skill folder that has a SKILL.md (shared scripts go in direct/).\n' "$unresolved"; fail=1; }

r=$d/r
fixture() {
  rm -rf "$r"; mkdir -p "$r/skills/a" "$r/skills/old/scripts"; : > "$r/skills/old/scripts/tool"
  printf 'one\ntwo\nrun %s now\n' "$1" > "$r/skills/a/SKILL.md"
  [ "$2" = 0 ] || { : > "$r/skills/old/SKILL.md"; rm "$r/skills/old/scripts/tool"; }
}
uninstalled="has no SKILL.md, so skillshare will not install it. Fix: move the file into a skill folder that has a SKILL.md (shared scripts go in direct/) and point this line there."
for ref in '~/.claude/skills/old/scripts/tool' '${CLAUDE_SKILL_DIR}/../old/scripts/tool'; do
  fixture "$ref" 0
  expect "US-1.AC2 no SKILL.md: $ref" "$r" 1 "skills/a/SKILL.md:3: $ref: old $uninstalled"
done
fixture '~/.claude/skills/old/scripts/tool' 1
expect "US-1.AC2 missing file" "$r" 1 "skills/a/SKILL.md:3: ~/.claude/skills/old/scripts/tool: no such file in the repo. Fix: point this line at a file that exists, or add the file."
fixture '~/.claude/skills/<x>/scripts/tool' 0
expect "US-1.AC2 placeholder skipped" "$r" 0 ""

g=$d/g; mkdir -p "$g/skills/a"; printf 'clean\n' > "$g/skills/a/SKILL.md"
git -C "$g" init -q; git -C "$g" add -A
mkdir -p "$g/.claude/worktrees/x/docs"; printf 'run ~/.claude/skills/old/scripts/tool\n' > "$g/.claude/worktrees/x/docs/note.md"
expect "US-1.AC1 untracked files skipped in a git repo" "$g" 0 ""

stale='run ~/.claude/skills/old/scripts/tool'
for kind in plain git; do
  for hist in docs/x.md DECISIONS.md; do
    hr=$d/hist-$kind-${hist%%/*}; mkdir -p "$hr/skills/a" "$hr/$(dirname "$hist")"
    printf 'clean\n' > "$hr/skills/a/SKILL.md"; printf '%s\n' "$stale" > "$hr/$hist"
    [ $kind = plain ] || { git -C "$hr" init -q; git -C "$hr" add -A; }
    expect "history skipped ($kind): $hist" "$hr" 0 ""
  done
done

[ $fail = 0 ] && echo "OK lint-skill-paths-test"; exit $fail
