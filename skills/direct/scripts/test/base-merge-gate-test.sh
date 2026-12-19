#!/usr/bin/env bash
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
want='Fix: run git merge origin/main, then re-run.'

r=$d/r; mkdir -p "$r"; cd "$r" || exit 1
git init -q -b main; git config user.email t@t; git config user.name t
echo one > a.txt; git add -A; git commit -qm init
git checkout -q -b feature/x
git checkout -q main; echo two > m.txt; git add -A; git commit -qm m
git update-ref refs/remotes/origin/main HEAD; git checkout -q feature/x
mkdir -p docs/work/x
printf '# X\n\nStatus: approved\nBranch: feature/x\nBase: origin/main\nDate: 2026-12-02\n\n## Problem\n\nP.\n\n## User stories\n\n### US-1 X\n\n- US-1.AC1: Given a, when b, then c.\n\n## Out of Scope\n\n- o.\n\n## Manual check\n\n1. m.\n' > docs/work/x/spec.md
index() {
  local fix_row=$1 label=$2
  { printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: origin/main\nTest command: `true`\n\n'
    printf '| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | x | none | done abc1234 |\n%s\n## Parts\n\n- P1: US-1.AC1; files: a.txt\n' "$fix_row"
    [ -z "$fix_row" ] || printf -- '- F01: US-1.AC1; files: a.txt\n'
    printf '\n## Rulings\n'; } > docs/work/x/index.md
  git add -A; git commit -qm "index $label"
}
gate() { out=$("$wf" gate docs/work/x/spec.md --direct 2>&1); rc=$?; }

index '| F01 | fix | none | todo |' todo; gate
if [ $rc != 1 ] || ! grep -q "$want\$" <<<"$out"; then
  printf 'FAIL US-1.AC3: todo F01 on a branch without origin/main: exit %s, got:\n%s\n' $rc "$out"
  echo "Fix: in wf gate --direct, print a line ending '$want' and exit 1 when the index beside the spec has a todo F line and HEAD does not contain its Base."
  fail=1
fi
for st in done none; do
  if [ $st = done ]; then index '| F01 | fix | none | done abc1234 |' done; else index '' none; fi; gate
  if [ $rc != 0 ] || [ -n "$out" ]; then
    printf 'FAIL US-1.AC3: F01 %s on a branch without origin/main: exit %s, got:\n%s\n' $st $rc "$out"
    echo "Fix: in wf gate --direct, refuse a branch without its Base only while a fix line is todo."
    fail=1
  fi
done

review() {
  local verdict=$1 label=$2 sha
  sha=$(git rev-parse HEAD)
  printf '# X: final review\n\nVerdict: %s\nSpec: docs/work/x/spec.md\nRange: origin/main...%s\nMode: full\nDate: 2026-12-02\n\n## Fix lines\n\n%s\n' \
    "$verdict" "$sha" "$([ "$verdict" = FAIL ] && echo 'F01 fix: fixes US-1.AC1' || echo none)" > docs/work/x/review.md
  git add -A; git commit -qm "review $label"
}

review FAIL with-index-done
index '| F01 | fix | none | done abc1234 |' done-with-fail-review; gate
if [ $rc != 0 ] || [ -n "$out" ]; then
  printf 'FAIL base-merge gate: done F01 in index.md with FAIL review.md: exit %s, got:\n%s\n' $rc "$out"
  echo "Fix: in wf gate --direct, let index.md take precedence over review.md when index.md exists."
  fail=1
fi

git rm -q docs/work/x/index.md; git commit -qm "remove index"
review FAIL solo-fail; gate
if [ $rc != 1 ] || ! grep -q "$want\$" <<<"$out"; then
  printf 'FAIL solo fail-review gate: FAIL review.md without index.md on a branch lacking origin/main: exit %s, got:\n%s\n' $rc "$out"
  echo "Fix: in wf gate --direct, print a line ending '$want' and exit 1 when index.md is absent, review.md beside the spec has Verdict: FAIL, and HEAD does not contain Base."
  fail=1
fi

review PASS solo-pass; gate
if [ $rc != 0 ] || [ -n "$out" ]; then
  printf 'FAIL solo pass-review gate: PASS review.md without index.md on a branch lacking origin/main: exit %s, got:\n%s\n' $rc "$out"
  echo "Fix: in wf gate --direct, refuse a solo branch lacking Base only when review.md has Verdict: FAIL."
  fail=1
fi

git update-ref -d refs/remotes/origin/main
review FAIL solo-unresolved; gate
if [ $rc != 0 ] || [ -n "$out" ]; then
  printf 'FAIL solo unresolved-base gate: FAIL review.md with a Base that does not resolve: exit %s, got:\n%s\n' $rc "$out"
  echo "Fix: in wf gate --direct, refuse only when git merge-base --is-ancestor <Base> HEAD exits 1; a Base that does not resolve prints nothing."
  fail=1
fi

git update-ref refs/remotes/origin/main main
git merge -q --no-edit origin/main
review FAIL solo-merged; gate
if [ $rc != 0 ] || [ -n "$out" ]; then
  printf 'FAIL solo merged-base gate: FAIL review.md after merging origin/main: exit %s, got:\n%s\n' $rc "$out"
  echo "Fix: in wf gate --direct, pass when HEAD already contains Base."
  fail=1
fi

git update-ref -d refs/remotes/origin/main
index '| F01 | fix | none | todo |' unresolved; gate
if [ $rc != 0 ] || [ -n "$out" ]; then
  printf 'FAIL base-merge gate: todo F01 with a Base that does not resolve: exit %s, got:\n%s\n' $rc "$out"
  echo "Fix: in wf gate --direct, refuse only when git merge-base --is-ancestor <Base> HEAD exits 1; a Base that does not resolve prints nothing."
  fail=1
fi

[ $fail = 0 ] && echo "OK base-merge-gate-test"; exit $fail
