#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL state-machine-test: $*"; fail=1; }

. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)
sm=$s/state-machine
fix() { printf '%s. Fix: replace %s with one status (an enum or tagged union) set in one named place; if they are independent, grade this line false alarm.' "$1" "$2"; }
mk() { local r=$1; shift; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD); fx_commit "$r" 'feat: x' "$@" >/dev/null; }
run() { local r=$1; shift; (cd "$r" && "$sm" "$@") 2>&1; }

TS_PAIR='const [busy, setBusy] = useState(false)
const [error, setError] = useState<string | null>(null)'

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

set -- src/fold1.py $'self.is_done = False\nself.isDone = None' src/fold2.py $'self.is_loading = False\nself.is_done = None' \
  src/has.ts $'hasFailed: boolean\nhasStarted: boolean'
i=0
for m in true false True False None null nil NULL nullptr undefined; do i=$((i + 1)); set -- "$@" "src/m$i.x" $'loading = '"$m"$'\nfailed = '"$m"; done
for m in bool boolean Bool Boolean Optional Option Maybe; do i=$((i + 1)); set -- "$@" "src/m$i.x" "$m loading"$'\n'"$m failed"; done
i=$((i + 1)); set -- "$@" "src/m$i.x" $'loading: Error?\nfailed: Error?'; nm=$i
for w in loading pending running done error ready finished complete completed started success succeeded busy saving fetching submitting; do
  set -- "$@" "src/w-$w.x" "$w = false"$'\nfailed = false'
done
set -- "$@" src/w-failed.x $'failed = false\nerror = null'
mk "$d/a2b" "$@"
out=$(run "$d/a2b" "$base")
grep -q '^src/fold1.py:' <<<"$out" && bad "AC2 is_done and isDone are one name, got: $(grep '^src/fold1.py:' <<<"$out")"
grep -qxF "$(fix 'src/fold2.py: is_loading, is_done' 'is_loading, is_done')" <<<"$out" || bad "AC2 want src/fold2.py: is_loading, is_done, got: $out"
grep -qxF "$(fix 'src/has.ts: hasFailed, hasStarted' 'hasFailed, hasStarted')" <<<"$out" || bad "AC2 want src/has.ts: hasFailed, hasStarted, got: $out"
i=0; while [ $i -lt $nm ]; do i=$((i + 1))
  grep -qxF "$(fix "src/m$i.x: loading, failed" 'loading, failed')" <<<"$out" || bad "AC2 marker case src/m$i.x not flagged: $(sed -n 2p "$d/a2b/src/m$i.x")"
done
for w in loading pending running done error ready finished complete completed started success succeeded busy saving fetching submitting; do
  grep -qxF "$(fix "src/w-$w.x: $w, failed" "$w, failed")" <<<"$out" || bad "AC2 mode word $w not flagged"
done
grep -qxF "$(fix 'src/w-failed.x: failed, error' 'failed, error')" <<<"$out" || bad "AC2 mode word failed not flagged"

pre() { printf '%s\n' "$TS_PAIR" | sed "s|^|$1|"; }
mk "$d/a3n" src/one.ts 'saving: boolean' src/nomark.py $'done = run(job)\nstarted = time.monotonic()' \
  src/same.py $'finished = False\nfinished = True' src/app.test.tsx "$TS_PAIR" tests/app.tsx "$TS_PAIR" \
  README.md "$TS_PAIR" data.json "$TS_PAIR" \
  src/c1.ts "$(pre '// ')" src/c2.ts "$(pre '# ')" src/c3.ts "$(pre '/* ')" src/c4.ts "$(pre '   * ')" src/c5.sql "$(pre '-- ')" \
  src/q1.ts 'log("loading: true, error: null")' src/q2.ts "log('loading: true, error: null')" \
  src/word.py $'loading: trueish\nerror: Nonesuch' src/cmp.ts 'if (loading === false && error === null)'
out=$(run "$d/a3n" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC3 quiet cases printed (exit $rc): $out"
fx_repo "$d/a3u"; fx_commit "$d/a3u" 'feat: one' src/half.tsx 'const [busy, setBusy] = useState(false)' >/dev/null
base=$(git -C "$d/a3u" rev-parse HEAD); fx_commit "$d/a3u" 'feat: two' src/half.tsx "$TS_PAIR" >/dev/null
out=$(run "$d/a3u" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC3 pair half on an unchanged line printed (exit $rc): $out"
mk "$d/a3p" src/one.ts $'saving: boolean\nfailed: boolean' src/nomark.py $'done = False\nstarted = None' \
  src/same.py $'finished = False\ncompleted = True' src/app.tsx "$TS_PAIR" src/c.ts "$(pre '   ')" \
  src/q.ts 'log(loading: true, error: null)' src/word.py $'loading: true\nerror: None' src/cmp.ts 'if (loading = false && error = null)'
out=$(run "$d/a3p" "$base")
for want in 'src/one.ts: saving, failed' 'src/nomark.py: done, started' 'src/same.py: finished, completed' 'src/app.tsx: busy, error' \
  'src/c.ts: busy, error' 'src/q.ts: loading, error' 'src/word.py: loading, error' 'src/cmp.ts: loading, error'; do
  grep -qxF "$(fix "$want" "${want#*: }")" <<<"$out" || bad "AC3 control want '$want', got: $out"
done

set --; for f in notes.txt c.yaml c.yml c.toml x.lock d.csv p.html s.css i.svg DOC.MD; do set -- "$@" "$f" "$TS_PAIR"; done
mk "$d/a3x" "$@"
out=$(run "$d/a3x" "$base")
[ -z "$out" ] || bad "AC3 docs and config files printed: $out"

fx_repo "$d/a3d"; cut=$(fx_commit "$d/a3d" 'feat: pair' src/app.tsx "$TS_PAIR")
base=$(fx_commit "$d/a3d" 'fix: base drops pair' src/app.tsx 'const x = 1')
git -C "$d/a3d" checkout -q "$cut"
out=$(run "$d/a3d" "$base")
[ -z "$out" ] || bad "AC3 pair the base removed after the cut printed: $out"

mk "$d/a4" src/app.tsx "$TS_PAIR"; mkdir -p "$d/feat4"
out=$(run "$d/a4" "$base" --log "$d/feat4"); rc=$?
[ "$out" = "$(fix 'src/app.tsx: busy, error' 'busy, error')" ] && [ $rc = 0 ] || bad "AC4 --log run: exit $rc, out '$out'"
[ "$(cat "$d/feat4/check-warnings.log" 2>&1)" = 'state-machine final-review src/app.tsx: busy, error' ] \
  || bad "AC4 log: $(cat "$d/feat4/check-warnings.log" 2>&1)"
fx_commit "$d/a4" 'fix: moved' src/app.tsx $'import x from "x"\n\n'"$TS_PAIR" >/dev/null
run "$d/a4" "$base" --log "$d/feat4" >/dev/null
[ "$(cat "$d/feat4/check-warnings.log" 2>&1)" = 'state-machine final-review src/app.tsx: busy, error' ] \
  || bad "AC4 moved lines re-run: $(cat "$d/feat4/check-warnings.log" 2>&1)"
out=$(run "$d/a4" "$base" --log "$d/nodir"); rc=$?
[ "$out" = "ERROR state-machine: --log directory $d/nodir does not exist. Fix: pass docs/work/<feature>, the folder holding the spec." ] && [ $rc = 2 ] \
  || bad "AC4 missing --log dir: exit $rc, out '$out'"
[ ! -e "$d/nodir" ] || bad "AC4 missing --log dir was created"
out=$(run "$d/a4" "$base" --log); rc=$?
[ "$out" = 'ERROR state-machine: wrong arguments. Fix: run state-machine <BASE> [--log <feature-dir>] from the repo root.' ] && [ $rc = 2 ] \
  || bad "AC4 --log with no dir: exit $rc, out '$out'"
mkdir -p "$d/feat4e"
out=$(run "$d/a4" nosuchref --log "$d/feat4e"); rc=$?
[ "$out" = "ERROR state-machine: nosuchref is not a commit. Fix: pass the index's Base (e.g. origin/main), and run git fetch if it is a remote branch." ] && [ $rc = 2 ] \
  || bad "AC4 bad base with --log: exit $rc, out '$out'"
[ -z "$(ls -A "$d/feat4e")" ] || bad "AC4 bad base with --log wrote to the log dir: $(ls -A "$d/feat4e")"
mk "$d/a4m" src/a.ts $'loading: boolean\nfailed: boolean' src/b.ts $'loading: boolean\nfailed: boolean'; mkdir -p "$d/feat4m"
run "$d/a4m" "$base" --log "$d/feat4m" >/dev/null
[ "$(grep -c '^state-machine final-review src/[ab].ts: ' "$d/feat4m/check-warnings.log")" = 2 ] \
  && grep -q '^state-machine final-review src/a.ts: ' "$d/feat4m/check-warnings.log" \
  && grep -q '^state-machine final-review src/b.ts: ' "$d/feat4m/check-warnings.log" \
  || bad "AC4 two flagged files: $(cat "$d/feat4m/check-warnings.log")"
mk "$d/a4r" src/app.tsx "$TS_PAIR"; mkdir -p "$d/feat4r"
run "$d/a4r" "$base" --log "$d/feat4r" >/dev/null
fx_commit "$d/a4r" 'fix: swapped' src/app.tsx "$(printf '%s\n' "$TS_PAIR" | tac)" >/dev/null
run "$d/a4r" "$base" --log "$d/feat4r" >/dev/null
[ "$(grep -c '^state-machine final-review src/app.tsx: ' "$d/feat4r/check-warnings.log")" = 1 ] \
  || bad "AC4 swapped lines re-run: $(cat "$d/feat4r/check-warnings.log")"
mk "$d/a4t" src/a.ts $'saving: boolean\nloading: boolean\nerror: string | null'; mkdir -p "$d/feat4t"
run "$d/a4t" "$base" --log "$d/feat4t" >/dev/null
fx_commit "$d/a4t" 'fix: reordered' src/a.ts $'loading: boolean\nerror: string | null\nsaving: boolean' >/dev/null
run "$d/a4t" "$base" --log "$d/feat4t" >/dev/null
[ "$(grep -c '^state-machine final-review src/a.ts: ' "$d/feat4t/check-warnings.log")" = 1 ] \
  || bad "AC4 three names reordered re-run: $(cat "$d/feat4t/check-warnings.log")"
skill=$s/../../final-review/SKILL.md
s5b=$(grep '^5b\. ' "$skill"); s7=$(grep '^7\. ' "$skill")
grep -qF 'scripts/state-machine "$BASE" --log docs/work/<feature>`' <<<"$s5b" || bad "AC4 SKILL.md step 5b does not run the check with --log"
grep -qF "the index's Base, also on a delta run" <<<"$s5b" || bad "AC4 SKILL.md step 5b does not say the check takes the index's Base on a delta run"
grep -qF 'a `state-machine` line is `real` when the named fields together mean one mode (they are set together or tested together to decide what to show or do), and `false alarm` otherwise' <<<"$s7" \
  || bad "AC4 SKILL.md step 7 does not tell the grader how to grade a state-machine line"

mk "$d/r1" src/app.tsx "$TS_PAIR"
orphan=$(git -C "$d/r1" commit-tree -m orphan "$(git -C "$d/r1" hash-object -t tree /dev/null)")
out=$(run "$d/r1" "$orphan"); rc=$?
[ "$out" = "ERROR state-machine: cannot diff $orphan...HEAD. Fix: run git fetch --unshallow, or pass a Base that shares history with HEAD." ] && [ $rc = 2 ] \
  || bad "review: Base with no shared history must fail, not pass clean: exit $rc, out '$out'"
out=$(run "$d/r1" "$base" --log ''); rc=$?
[ "$out" = 'ERROR state-machine: wrong arguments. Fix: run state-machine <BASE> [--log <feature-dir>] from the repo root.' ] && [ $rc = 2 ] \
  || bad "review: --log with an empty dir must fail: exit $rc, out '$out'"

[ $fail = 0 ] && echo "OK state-machine-test"; exit $fail
