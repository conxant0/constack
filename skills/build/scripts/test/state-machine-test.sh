#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL state-machine-test: $*"; fail=1; }

. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)
sm=$s/state-machine
fix() { printf '%s. Fix: replace %s with one status (an enum or tagged union) set in one named place; if they are independent, grade this line false alarm.' "$1" "$2"; }
# mk <dir> <path> <content> [<path> <content>]...: a repo whose base is $base and whose HEAD adds the files
mk() { local r=$1; shift; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD); fx_commit "$r" 'feat: x' "$@" >/dev/null; }
run() { local r=$1; shift; (cd "$r" && "$sm" "$@") 2>&1; }

TS_PAIR='const [busy, setBusy] = useState(false)
const [error, setError] = useState<string | null>(null)'

# US-1.AC1
mk "$d/a1" src/app.tsx "$TS_PAIR"
out=$(run "$d/a1" "$base"); rc=$?
[ "$out" = "$(fix 'src/app.tsx: busy, error' 'busy, error')" ] || bad "AC1 TS pair: got '$out'"
[ $rc = 0 ] || bad "AC1 flagged run exit $rc, want 0"
mk "$d/a1b" src/app.tsx 'const x = 1'
out=$(run "$d/a1b" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC1 clean run: exit $rc, out '$out'"
out=$(run "$d/a1"); rc=$?
[ "$out" = 'ERROR state-machine: wrong arguments. Fix: run state-machine <BASE> [--log <feature-dir>] from the repo root.' ] && [ $rc = 2 ] \
  || bad "AC1 no arguments: exit $rc, out '$out'"
out=$(run "$d/a1" nosuchref); rc=$?
[ "$out" = 'ERROR state-machine: nosuchref is not a commit. Fix: pass the index'"'"'s Base (e.g. origin/main), and run git fetch if it is a remote branch.' ] && [ $rc = 2 ] \
  || bad "AC1 bad base: exit $rc, out '$out'"
mkdir -p "$d/norepo"
out=$(GIT_CEILING_DIRECTORIES=$d run "$d/norepo" HEAD); rc=$?
[ "$out" = 'ERROR state-machine: not in a git repo. Fix: run it from the root of the branch under review.' ] && [ $rc = 2 ] \
  || bad "AC1 no repo: exit $rc, out '$out'"

# US-1.AC2
mk "$d/a2" src/r.rs $'loading: bool,\nerror: Option<String>,' src/g.go $'loading bool\nfailed  bool' \
  src/c.c $'bool loading = false;\nchar *error = NULL;' src/s.swift $'var isLoading = false\nvar error: Error?' \
  src/J.java $'private boolean loading;\nprivate String error = null;' src/p.py $'self.loading = False\nself.error = None' \
  src/four.ts $'loading: boolean\nerror: string | null\nsaving: boolean\nfailed: boolean'
out=$(run "$d/a2" "$base"); rc=$?
for want in 'src/r.rs: loading, error' 'src/g.go: loading, failed' 'src/c.c: loading, error' 'src/s.swift: isLoading, error' \
  'src/J.java: loading, error' 'src/p.py: loading, error' 'src/four.ts: loading, error, saving, failed'; do
  grep -qxF "$(fix "$want" "${want#*: }")" <<<"$out" || bad "AC2 want '$want', got: $out"
done
[ "$(grep -c . <<<"$out")" = 7 ] && [ $rc = 0 ] || bad "AC2 want 7 lines and exit 0, got exit $rc: $out"

[ $fail = 0 ] && echo "OK state-machine-test"; exit $fail
