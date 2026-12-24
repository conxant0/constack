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
fixture '${CLAUDE_SKILL_DIR}/references/gone.md' 0
expect "missing file in the skill's own folder" "$r" 1 'skills/a/SKILL.md:3: ${CLAUDE_SKILL_DIR}/../a/references/gone.md: no such file in the repo. Fix: point this line at a file that exists, or add the file.'
fixture '~/.claude/skills/<x>/scripts/tool' 0
expect "US-1.AC2 placeholder skipped" "$r" 0 ""

g=$d/g; mkdir -p "$g/skills/a"; printf 'clean\n' > "$g/skills/a/SKILL.md"
git -C "$g" init -q; git -C "$g" add -A
mkdir -p "$g/.claude/worktrees/x/docs"; printf 'run ~/.claude/skills/old/scripts/tool\n' > "$g/.claude/worktrees/x/docs/note.md"
expect "US-1.AC1 untracked files skipped in a git repo" "$g" 0 ""

for hist in docs/x.md DECISIONS.md; do
  mkdir -p "$g/docs" "$r/docs"; printf 'run ~/.claude/skills/old/scripts/tool\n' | tee "$r/$hist" > "$g/$hist"
done
git -C "$g" add -A docs DECISIONS.md
expect "history skipped in a git repo" "$g" 0 ""
expect "history skipped in a plain folder" "$r" 0 ""

[ $fail = 0 ] && echo "OK lint-skill-paths-test"; exit $fail
