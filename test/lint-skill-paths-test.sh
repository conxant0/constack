#!/usr/bin/env bash
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
lint=$repo/test/lint-skill-paths.sh
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
expect() { # expect <name> <root> <exit> <output>
  local out rc; out=$(bash "$lint" "$2" 2>&1); rc=$?
  [ "$rc" = "$3" ] && [ "$out" = "$4" ] || { printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$1" "$rc" "$out" "$3" "$4"; fail=1; }
}

expect "US-1.AC1 real repo" "$repo" 0 ""

h=$d/home; mkdir -p "$h/.claude/skills"
for s in "$repo"/skills/*/; do [ -f "$s/SKILL.md" ] && ln -s "${s%/}" "$h/.claude/skills/$(basename "$s")"; done
want=$(cd "$repo" && bash "$repo/skills/direct/scripts/wf" base 2>&1)
got=$(cd "$repo" && HOME=$h "$h/.claude/skills/direct/scripts/wf" base 2>&1); rc=$?
[ $rc = 0 ] && [ -n "$got" ] && [ "$got" = "$want" ] || { printf 'FAIL US-1.AC1 wf base through the installed direct skill: exit %s, got: %s\n' "$rc" "$got"; fail=1; }

[ $fail = 0 ] && echo "OK lint-skill-paths-test"; exit $fail
