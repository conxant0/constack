#!/usr/bin/env bash
set -u
PY=${1:-python3}
TOOL="$(cd "$(dirname "$0")/.." && pwd)/mutate-copy"
dir=$(mktemp -d); trap 'rm -rf "$dir"' EXIT
cd "$dir" && git init -q . && git config user.email t@t && git config user.name t

cat > copy.py <<'EOF'
PRICE = ("Costs 1 token per row. "
         "Totals are rounded.")
BUILT = PRICE + " More."
EOF
cat > check.py <<'EOF'
import copy, sys
sys.exit(0 if "1 token" in copy.PRICE else 1)
EOF
git add -A && git commit -qm base
before=$(shasum copy.py)

fail() { echo "FAIL: $*"; exit 1; }

out=$("$PY" "$TOOL" copy.py -- "$PY" check.py); rc=$?
[ $rc -eq 1 ] || fail "want exit 1 with a survivor, got $rc: $out"
echo "$out" | grep -q '^KILLED   copy.py:PRICE: Costs 1 token per row.$' || fail "tested sentence not KILLED: $out"
echo "$out" | grep -q '^SURVIVED copy.py:PRICE: Totals are rounded.$' || fail "untested sentence not SURVIVED: $out"
echo "$out" | grep -q '^SKIPPED  copy.py:BUILT' || fail "built constant not SKIPPED: $out"
echo "$out" | grep -q '^2 sentences: 1 killed, 1 survived, 1 constants skipped$' || fail "counts: $out"
[ "$(shasum copy.py)" = "$before" ] || fail "copy.py not restored"

cat > both.py <<'EOF3'
import copy, sys
sys.exit(0 if "1 token" in copy.PRICE and "rounded" in copy.PRICE else 1)
EOF3
out=$("$PY" "$TOOL" copy.py -- "$PY" both.py); rc=$?
[ $rc -eq 0 ] && echo "$out" | grep -q '^2 sentences: 2 killed, 0 survived' || fail "every sentence caught should exit 0, got $rc: $out"

sed -i.bak 's/Totals are rounded\./Totals are rounded. Ask before a paid step./' copy.py && rm copy.py.bak
git commit -qam "add a sentence"
out=$("$PY" "$TOOL" --base HEAD~1 copy.py -- "$PY" check.py); rc=$?
[ $rc -eq 1 ] && echo "$out" | grep -q '^1 sentences: 0 killed, 1 survived' || fail "--base: $rc: $out"
out=$("$PY" "$TOOL" --base HEAD copy.py -- "$PY" check.py); rc=$?
[ $rc -eq 0 ] && echo "$out" | grep -q '^0 sentences to check' || fail "--base HEAD should check nothing: $rc: $out"

out=$("$PY" "$TOOL" copy.py -- "$PY" -c 'raise SystemExit(1)'); rc=$?
[ $rc -eq 2 ] && echo "$out" | grep -q 'fails before any edit' || fail "failing baseline should exit 2 with 'fails before any edit', got $rc: $out"

cat > exact.py <<'EOF2'
import copy, hashlib, sys
sys.exit(0 if hashlib.md5(copy.PRICE.encode()).hexdigest() == sys.argv[1] else 1)
EOF2
sum=$("$PY" -c 'import copy, hashlib; print(hashlib.md5(copy.PRICE.encode()).hexdigest())')
out=$("$PY" "$TOOL" copy.py -- "$PY" exact.py "$sum"); rc=$?
[ $rc -eq 2 ] && echo "$out" | grep -q 'becomes a tab' || fail "snapshot in the command should exit 2, got $rc: $out"
[ -z "$(git status --porcelain copy.py)" ] || fail "copy.py not restored after the probe"

out=$("$PY" "$TOOL" copy.py "$PY" check.py); rc=$?
[ $rc -eq 2 ] && echo "$out" | grep -q '^usage: mutate-copy' || fail "no -- should exit 2 with the usage line, got $rc: $out"

printf 'NOTE = "café"\nMSG = "One. Two."\n' > accent.py
printf 'import accent, sys\nsys.exit(0 if "One." in accent.MSG else 1)\n' > accent_check.py
git add accent.py && git commit -qm "accent"
out=$("$PY" "$TOOL" --only MSG accent.py -- "$PY" accent_check.py); rc=$?
echo "$out" | grep -q '^SURVIVED accent.py:MSG: Two.$' || fail "a literal after a non-ASCII line should be edited at its byte offset, got $rc: $out"

echo "X = 'a.'" >> copy.py
out=$("$PY" "$TOOL" copy.py -- "$PY" check.py); rc=$?
[ $rc -eq 2 ] || fail "dirty file should exit 2, got $rc: $out"
echo ok
