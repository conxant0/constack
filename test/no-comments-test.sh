#!/usr/bin/env bash
# no-comments-test.sh: commits real files in a throwaway repo with git-hooks/ switched on. Prints FAIL lines, exit 1 on any.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d) || exit 1; trap 'rm -rf "$d"' EXIT
fail=0
f() { echo "FAIL $*"; fail=1; }
export HOME=$d/home GIT_CONFIG_NOSYSTEM=1; mkdir -p "$HOME"
git config --global core.hooksPath "$repo/git-hooks"
git config --global user.name t; git config --global user.email t@t; git config --global init.defaultBranch main
r=$d/r; git init -q "$r"; cd "$r" || exit 1

try() { printf '%s\n' "$2" > "$1"; git add -A; out=$(git commit -q -m x 2>&1); rc=$?; }
blocked() { try "$1" "$2"; [ $rc != 0 ] || f "went through: $1: $2"; git rm -qf --cached "$1"; rm -f "$1"; }
passes() { try "$1" "$2"; [ $rc = 0 ] || { f "blocked: $1: $2: $out"; git rm -qf --cached "$1"; rm -f "$1"; }; }

blocked a.py '# todo: handle errors'
grep -q 'a.py:1: # todo: handle errors' <<<"$out" || f "the message does not name the line: $out"
grep -q 'Fix: delete each one' <<<"$out" || f "no Fix line: $out"
blocked b.py 'x = 1  # one'
blocked c.ts 'const a = 1 // one'
blocked d.tsx 'const a = <p>{/* title */}</p>'
blocked e.ts $'/**\n * Adds.\n */\nexport const a = 1'
blocked f.ts 'const a = b ? 1 : // no'
blocked g.py $'import a  # noqa: F401\n# keep this for now'

passes h.py $'#!/usr/bin/env python3\n"""What it does."""\nx = "# no"  # noqa: E501'
passes i.tsx $'// eslint-disable-next-line no-console\nconst u = "https://a.b" + `//${"/*"}//` + /\\/\\/x/.source\nconst p = <p>see https://a.b</p>'
passes j.ts $'// The API returns 200 with an error inside.\n// https://example.com/docs/errors\nconst a = 1'
passes k.py $'# Copyright 2026 Someone\n# Licensed under MIT\nx = 1'
passes l.md '# A heading'
passes m.tsx $'const a = <code>// hi</code>\nconst b = <p>src/*.ts and */</p>'
passes n.py 'x = f()  # pyright: ignore'
blocked q.js $'// global state shared by every request\nlet a = 1'
blocked o.jsx $'const a = [<B c={1} />, // home\n]'
blocked p.mjs $'const a = `${b ? `x` : {c: 1}.c}` // why'
passes routeTree.gen.ts '// made by a tool'

printf '# old\nx = 1\n' > old.py; git add -A; git commit -q --no-verify -m old
passes old.py $'# old\nx = 2'
printf 'x = 1  # beside\n' > near.py; git add -A; git commit -q --no-verify -m near
passes near.py 'x = 2  # beside'
printf '/**\n * Adds two\n * numbers.\n */\nfunction a() {}\n' > doc.js; git add -A; git commit -q --no-verify -m doc
passes doc.js $'  /**\n   * Adds two\n   * numbers.\n   */\n  function a() {}'
passes doc.js $'  /**\n   * Adds two\n   * integers.\n   */\n  function a() {}'
blocked doc.js $'  /**\n   * Adds two\n   * whole numbers.\n   * Todo: floats.\n   */\n  function a() {}'
printf 'x = 2\n' > old.py; passes taken.py $'def g():\n    # old\n    return 2'

printf 'x = 1\n' > part.py; git add part.py; printf '# not staged\nx = 1\n' > part.py
out=$(git commit -q -m part 2>&1) || f "a comment that is not in the commit blocked it: $out"
git checkout -q part.py

git checkout -q -b theirs; printf '# theirs\nz = 1\n' > t.py; echo theirs > l.md; git add -A; git commit -q --no-verify -m theirs
git checkout -q main; echo mine > l.md; git commit -qam mine
git merge -q theirs >/dev/null 2>&1; echo both > l.md; git add -A
out=$(git commit -q --no-edit 2>&1) || f "a merge that brings someone else's comment was blocked: $out"
git checkout -q -b squash main~1; git merge -q --squash theirs >/dev/null 2>&1; git add -A
out=$(git commit -q -m squash 2>&1) || f "a squash that brings someone else's comment was blocked: $out"

printf '#!/bin/sh\nexit 127\n' > "$d/python3"; chmod +x "$d/python3"; echo a >> l.md; git add -A
out=$(PATH=$d:$PATH git commit -q -m x 2>&1) || f "a broken python3 stopped the commit: $out"
grep -q 'were not checked. Fix:' <<<"$out" || f "a broken python3 was not reported: $out"
exit $fail
