#!/usr/bin/env bash
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/try-breaks
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
cd "$d" && git init -q . && git config user.email t@t && git config user.name t && git config core.hooksPath /dev/null
for f in a b c; do echo v=1 > $f.txt; done; git add -A && git commit -qm base
for f in a b c; do echo v=2 > $f.txt; git diff -- $f.txt > p$f.diff; git checkout -q -- $f.txt; done; git add -A && git commit -qm patches
echo v=2 > new.txt; git add -N new.txt; git diff -- new.txt > pn.diff; git rm -q --cached new.txt; rm new.txt; git add -A && git commit -qm new-file-patch
CHECK='if grep -q v=2 a.txt b.txt c.txt; then echo "FAIL: t"; exit 1; fi'
FIX='. Fix: use a test command that only runs the tests and rewrites no source file, then re-run.'
TOOLFIX='Fix: in skills/direct/scripts/try-breaks, after each run of the test command check the files the patches touch, and on a change print the command FAIL line, put the files back and exit 2.'
case_() {
  local name=$1 cmd=$2 want=$3; shift 3
  out=$("$tool" "$cmd" "$@" 2>/dev/null); rc=$?
  [ "$rc" = 2 ] && [ "$out" = "$want" ] || { printf 'FAIL AC8: %s, got exit %s:\n%s\nwant (exit 2):\n%s\n%s\n' "$name" "$rc" "$out" "$want" "$TOOLFIX"; fail=1; }
  [ -z "$(git status --short)" ] || { printf 'FAIL AC8: %s left git status changed:\n%s\n%s\n' "$name" "$(git status --short)" "$TOOLFIX"; fail=1; git checkout -q -- .; }
}
c="echo v=9 > a.txt; $CHECK"
case_ "a command that rewrites a patched file on the run with no patch" "$c" \
  "FAIL $c: the test command changed a.txt$FIX" pa.diff pb.diff
c="echo v=9 > a.txt; echo v=9 > b.txt; exit 1"
case_ "a failing no-patch run that rewrites two patched files gets only the changed line" "$c" \
  "FAIL $c: the test command changed a.txt, b.txt$FIX" pa.diff pb.diff
c="if grep -q v=2 b.txt; then echo v=9 > b.txt; fi; $CHECK"
case_ "a command that rewrites a patched file only with a patch applied stops there" "$c" \
  "caught pa.diff: FAIL: t
FAIL $c: the test command changed b.txt$FIX" pa.diff pb.diff pc.diff
c="if grep -q v=2 a.txt; then echo v=9 > b.txt; fi; $CHECK"
case_ "a command that rewrites another patch's file while a patch is applied stops there" "$c" \
  "FAIL $c: the test command changed b.txt$FIX" pa.diff pb.diff
c="echo v=9 > a.txt; $CHECK"
case_ "a new-file patch beside a rewrite on the run with no patch is put back" "$c" \
  "FAIL $c: the test command changed a.txt$FIX" pn.diff pa.diff
c="if [ -f new.txt ]; then echo v=9 > a.txt; fi; $CHECK"
case_ "a rewrite while a new-file patch is applied is put back" "$c" \
  "caught pa.diff: FAIL: t
FAIL $c: the test command changed a.txt$FIX" pa.diff pn.diff
c="echo v=9 > new.txt; $CHECK"
case_ "a command that writes the file a new-file patch adds is put back" "$c" \
  "FAIL $c: the test command changed new.txt$FIX" pn.diff pa.diff
[ $fail = 0 ] && echo "OK try-breaks-rewrite-test"
exit $fail
