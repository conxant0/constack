#!/usr/bin/env bash
set -u
PY=${1:-python3}
tool=$(cd "$(dirname "$0")/.." && pwd)/try-breaks
. "$(dirname "$0")/lib-fixture.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
cd "$d" && git init -q . && git config user.email t@t && git config user.name t && git config core.hooksPath /dev/null
mkdir -p brk sub
cat > calc.py <<'PYEOF'
import os
LIMIT = 3


def allowed(n):
    if n < 0:
        return False
    return n <= LIMIT
PYEOF
cat > run.py <<'PYEOF'
import sys
import calc
bad = 0
if not (calc.allowed(3) and not calc.allowed(4)):
    print("FAIL: test_limit")
    bad = 1
sys.exit(bad)
PYEOF
echo keep > sub/notes.txt
git add -A && git commit -qm base
TESTS="PYTHONDONTWRITEBYTECODE=1 $PY run.py"
mkpatch() { sedi "$2" calc.py; git diff -- calc.py > "brk/$1.diff"; git checkout -q -- calc.py; }
mkpatch limit 's/^LIMIT = 3/LIMIT = 4/'
mkpatch neg 's/if n < 0:/if n < -1:/'
git add -A && git commit -qm patches
tb() { out=$(cd "$1" && shift && "$tool" "$@" 2>/dev/null); rc=$?; }
want() { # want <name> <rc> <stdout>
  [ "$rc" = "$2" ] && [ "$out" = "$3" ] || { printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$1" "$rc" "$out" "$2" "$3"; fail=1; }
}
clean() { [ "$(git status --short)" = "$1" ] || { printf 'FAIL %s: git status changed:\n%s\n' "$2" "$(git status --short)"; fail=1; }; }

before=$(git status --short)
tb "$d/sub" "$TESTS" ../brk/limit.diff ../brk/neg.diff
[ "$out" = "caught ../brk/limit.diff: FAIL: test_limit
missed ../brk/neg.diff" ] || { printf 'FAIL AC1: caught and missed lines in order, from a subfolder, got:\n%s\n' "$out"; fail=1; }
clean "$before" "AC1"
grep -q '^LIMIT = 3$' calc.py && grep -q 'if n < 0:' calc.py || { echo "FAIL AC1: calc.py not put back"; fail=1; }

mkpatch imp 's/^import os$/import nosuchmod/'
tb "$d" "$TESTS" brk/imp.diff brk/limit.diff
[ "$out" = "crashed brk/imp.diff: ModuleNotFoundError: No module named 'nosuchmod'
caught brk/limit.diff: FAIL: test_limit" ] || { printf 'FAIL AC2: a break that stops the tests running is crashed, not caught, got:\n%s\n' "$out"; fail=1; }
tb "$d" "grep -q '^LIMIT = 3' calc.py" brk/limit.diff
[ "$out" = "crashed brk/limit.diff: (no output)" ] || { printf 'FAIL AC2: a crash with no output, got:\n%s\n' "$out"; fail=1; }
rm brk/imp.diff

tb "$d" "$TESTS" brk/limit.diff
want "AC3: every patch caught exits 0" 0 "caught brk/limit.diff: FAIL: test_limit"
tb "$d" "$TESTS" brk/limit.diff brk/neg.diff
want "AC3: a missed patch exits 1" 1 "caught brk/limit.diff: FAIL: test_limit
missed brk/neg.diff"
tb "$d" "grep -q '^LIMIT = 3' calc.py" brk/limit.diff
want "AC3: a crashed patch exits 1" 1 "crashed brk/limit.diff: (no output)"

[ $fail = 0 ] && echo "OK try-breaks-test"
exit $fail
