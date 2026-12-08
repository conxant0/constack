#!/usr/bin/env bash
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/try-breaks
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
cd "$d" && git init -q . && git config user.email t@t && git config user.name t && git config core.hooksPath /dev/null
echo v=1 > app.txt; git add -A && git commit -qm base
echo v=2 > app.txt; git diff -- app.txt > p.diff; git checkout -q -- app.txt; git add -A && git commit -qm patch
out=$("$tool" "if grep -q v=2 app.txt; then echo ' FAIL  src/a.test.ts [ src/b.test.ts ]'; echo boom; exit 1; fi" p.diff 2>/dev/null); rc=$?
[ $rc = 0 ] && [ "$out" = "caught p.diff:  FAIL  src/a.test.ts [ src/b.test.ts ]" ] || { printf 'FAIL AC7: a FAIL line whose bracketed path differs from its file is a test failure, got exit %s:\n%s\nFix: in skills/direct/scripts/try-breaks, skip a vitest load line only when the path in square brackets is the same path that follows FAIL.\n' "$rc" "$out"; fail=1; }
[ -z "$(git status --short)" ] || { echo "FAIL AC7: tree not clean"; fail=1; }
[ $fail = 0 ] && echo "OK try-breaks-load-fail-path-test"
exit $fail
