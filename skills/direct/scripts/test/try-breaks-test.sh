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
want() {
  [ "$rc" = "$2" ] && [ "$out" = "$3" ] || { printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$1" "$rc" "$out" "$2" "$3"; fail=1; }
}
clean() { [ "$(git status --short)" = "$1" ] || { printf 'FAIL %s: git status changed:\n%s\n' "$2" "$(git status --short)"; fail=1; }; }

before=$(git status --short)
tb "$d/sub" "$TESTS" ../brk/limit.diff ../brk/neg.diff
[ "$out" = "caught ../brk/limit.diff: FAIL: test_limit
missed ../brk/neg.diff" ] || { printf 'FAIL AC1: caught and missed lines in order, from a subfolder, got:\n%s\n' "$out"; fail=1; }
clean "$before" "AC1"
grep -q '^LIMIT = 3$' calc.py && grep -q 'if n < 0:' calc.py || { echo "FAIL AC1: calc.py not put back"; fail=1; }
tb "$d" "echo 'FAIL: x'; exit 0" brk/limit.diff
[ "$out" = "missed brk/limit.diff" ] || { printf 'FAIL AC1: a command that prints FAIL: x and exits 0 is missed, got:\n%s\nFix: in skills/direct/scripts/try-breaks, check the exit code before looking for a FAIL line.\n' "$out"; fail=1; }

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
tb "$d" "$TESTS" brk/neg.diff brk/limit.diff
want "AC3: a missed patch before a caught one exits 1" 1 "missed brk/neg.diff
caught brk/limit.diff: FAIL: test_limit"
tb "$d" "grep -q '^LIMIT = 3' calc.py" brk/limit.diff
want "AC3: a crashed patch exits 1" 1 "crashed brk/limit.diff: (no output)"

mkpatch imp 's/^import os$/import nosuchmod/'; git add brk/imp.diff && git commit -qm imp
echo local >> sub/notes.txt
before=$(git status --short)
tb "$d" "$TESTS" brk/imp.diff
case $out in "crashed brk/imp.diff: "*) ;; *) printf 'FAIL AC4: want a crashed line, got:\n%s\n' "$out"; fail=1 ;; esac
clean "$before" "AC4: a patch whose test command crashes, beside an uncommitted change"
for sig in INT TERM; do
m=$(mktemp -d)
"$PY" - "$sig" "$m/started" "$tool" "if grep -q '^LIMIT = 4' calc.py; then touch '$m/started'; sleep 30; fi" brk/limit.diff <<'PYEOF'
import os, signal, subprocess, sys, time
sig = getattr(signal, "SIG" + sys.argv[1])
p = subprocess.Popen(sys.argv[3:], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                     preexec_fn=lambda: signal.signal(signal.SIGINT, signal.SIG_DFL))
for _ in range(300):
    if os.path.exists(sys.argv[2]): break
    time.sleep(0.05)
os.killpg(p.pid, sig)
try: p.wait(timeout=20)
except subprocess.TimeoutExpired: os.killpg(p.pid, signal.SIGKILL); p.wait()
PYEOF
[ -e "$m/started" ] || { echo "FAIL AC4 SIG$sig: the test command never ran with the patch applied"; fail=1; }
rm -rf "$m"
[ "$(git status --short)" = "$before" ] || { printf 'FAIL AC4: SIG%s while the test command runs with a patch applied left git status changed:\n%s\nFix: keep patch_restore running on %s in skills/direct/scripts/patch-lib.sh (its EXIT trap or a %s trap).\n' "$sig" "$(git status --short)" "$sig" "$sig"; fail=1; git checkout -q -- calc.py; }
done
git checkout -q -- calc.py sub/notes.txt

: > brk/empty.diff
mkpatch stale 's/^LIMIT = 3/LIMIT = 9/'; sedi 's/^-LIMIT = 3/-LIMIT = 7/' brk/stale.diff
git add brk && git commit -qm bad-patches
m=$(mktemp -d)
LOGGED="echo ran >> '$m/log'; $TESTS"
refused() {
  local name=$1 w=$2; shift 2
  local before; before=$(git status --short)
  tb "$d" "$@"
  want "$name" 2 "$w"
  [ ! -e "$m/log" ] || { echo "FAIL $name: the test command ran"; fail=1; rm -f "$m/log"; }
  clean "$before" "$name"
}
FIX_MISSING=". Fix: save the break with git diff --output=<patch> -- <the files you changed>, then re-run."
FIX_EMPTY=". Fix: make the break first, then save it with git diff --output=<patch> -- <the files you changed> before you restore them."
FIX_DIRTY=". Fix: commit or stash them, then re-run."
FIX_STALE=". Fix: re-make it with git diff against this branch's HEAD, then re-run."
refused "AC5: missing patch" "FAIL brk/nope.diff: no such patch file$FIX_MISSING" "$LOGGED" brk/limit.diff brk/nope.diff
refused "AC5: empty patch" "FAIL brk/empty.diff: the patch is empty$FIX_EMPTY" "$LOGGED" brk/empty.diff brk/limit.diff
refused "AC5: patch that does not apply" "FAIL brk/stale.diff: the patch does not apply$FIX_STALE" "$LOGGED" brk/limit.diff brk/stale.diff
refused "AC5: every bad patch gets one line, in order" "FAIL brk/stale.diff: the patch does not apply$FIX_STALE
FAIL brk/nope.diff: no such patch file$FIX_MISSING
FAIL brk/empty.diff: the patch is empty$FIX_EMPTY" "$LOGGED" brk/stale.diff brk/limit.diff brk/nope.diff brk/empty.diff
echo '# local' >> calc.py
refused "AC5: unstaged change in a touched file" "FAIL brk/neg.diff: calc.py has uncommitted changes$FIX_DIRTY" "$LOGGED" brk/neg.diff
git add calc.py
refused "AC5: staged change in a touched file" "FAIL brk/neg.diff: calc.py has uncommitted changes$FIX_DIRTY" "$LOGGED" brk/neg.diff
git reset -q && git checkout -q -- calc.py
sedi 's/if n < 0:/if n < 5:/' calc.py
refused "AC5: a touched file whose uncommitted change also stops the patch applying gets the uncommitted-changes line" "FAIL brk/neg.diff: calc.py has uncommitted changes$FIX_DIRTY" "$LOGGED" brk/neg.diff
git checkout -q -- calc.py
before=$(git status --short)
tb "$d" "echo ran >> '$m/log'; echo boom; exit 1" brk/limit.diff
want "AC5: the command fails with no patch applied" 2 "FAIL echo ran >> '$m/log'; echo boom; exit 1: the test command fails with no patch applied: boom. Fix: correct the command so it passes on this branch, then re-run."
[ "$(cat "$m/log" 2>/dev/null)" = ran ] || { echo "FAIL AC5: the failing command should run once, with no patch"; fail=1; }
clean "$before" "AC5: the command fails with no patch applied"
rm -rf "$m"

USAGE='usage: try-breaks "<test command>" <patch>... Fix: pass the test command as one quoted argument, then at least one patch file.'
before=$(git status --short)
tb "$d"
want "AC6: no test command" 2 "$USAGE"
tb "$d" "$TESTS"
want "AC6: a test command and no patches" 2 "$USAGE"
tb "$d" "" brk/limit.diff
want "AC6: an empty test command" 2 "$USAGE"
tb "$d" " 	 " brk/limit.diff
want "AC6: a test command of only whitespace" 2 "$USAGE"
clean "$before" "AC6"

[ $fail = 0 ] && echo "OK try-breaks-test"
exit $fail
