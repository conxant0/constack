#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$d"' EXIT
export TMPDIR=$d/tmp HOME=$d/home; mkdir -p "$TMPDIR" "$HOME"
fail=0
bad() { echo "FAIL review-lanes-reuse-test: $*"; fail=1; }

r=$d/repo
mkdir -p "$r/docs/work/f"
git -C "$r" init -q -b main
git -C "$r" config user.email t@t
git -C "$r" config user.name t
mark=$d/ran
cat > "$r/run.sh" <<EOF
#!/usr/bin/env bash
echo ran >> "$mark"
[ ! -f "$d/fail-next" ]
EOF
echo 'v1' > "$r/app.sh"
printf 'Test command: `bash run.sh`\n' > "$r/docs/work/f/index.md"
git -C "$r" add -A
git -C "$r" commit -qm init

sha1=$(git -C "$r" rev-parse HEAD)
short1=${sha1:0:8}
log=$(cd "$r" && cd "$(git rev-parse --git-common-dir)" && pwd -P)/suite-runs.tsv

out=$("$s/review-lanes" "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] || bad "initial run failed (rc=$rc): $out"
n1=$(wc -l < "$log" | tr -d ' ')

rm -f "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && grep -q "^LANE clean: PASS reused=$short1 at=" <<<"$out" || bad "exact HEAD did not reuse (rc=$rc): $out"
[ ! -f "$mark" ] || bad "exact HEAD reuse still ran suite"
[ "$(wc -l < "$log" | tr -d ' ')" = "$n1" ] || bad "reuse appended a duplicate log line"

rm -f "$mark"
out=$(cd "$r" && "$s/review-lanes" --reuse --cmd "bash run.sh" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && grep -q "^LANE clean: PASS reused=$short1 at=" <<<"$out" || bad "--reuse --cmd did not reuse (rc=$rc): $out"
[ ! -f "$mark" ] || bad "--reuse --cmd still ran suite"

rm -f "$mark"
out=$("$s/review-lanes" "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] && ! grep -q 'reused=' <<<"$out" || bad "run without --reuse did not run fresh (rc=$rc): $out"

printf '\n- note\n' >> "$r/docs/work/f/index.md"
git -C "$r" commit -qam 'docs(build): P1 done'
rm -f "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && grep -q "^LANE clean: PASS reused=$short1 at=" <<<"$out" || bad "docs/work-only commit did not reuse (rc=$rc): $out"
[ ! -f "$mark" ] || bad "docs/work-only reuse still ran suite"

rm -f "$mark"
out=$(cd "$r" && "$s/review-lanes" --reuse --cmd "bash run.sh && true" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] && ! grep -q 'reused=' <<<"$out" || bad "different command reused previous pass (rc=$rc): $out"

echo 'v2' > "$r/app.sh"
git -C "$r" commit -qam 'change app'
rm -f "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] && ! grep -q 'reused=' <<<"$out" || bad "code change still reused previous pass (rc=$rc): $out"

echo 'dirty' >> "$r/app.sh"
rm -f "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] && ! grep -q 'reused=' <<<"$out" || bad "dirty tree reused previous pass (rc=$rc): $out"
git -C "$r" checkout -q -- app.sh

touch "$d/fail-next"
"$s/review-lanes" "$r/docs/work/f/index.md" HEAD >/dev/null 2>&1 || true
rm -f "$d/fail-next" "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] && ! grep -q 'reused=' <<<"$out" || bad "reused earlier pass after newer fail on same HEAD (rc=$rc): $out"

printf '\n- note 2\n' >> "$r/docs/work/f/index.md"
git -C "$r" commit -qam 'docs(build): P2 done'
touch "$d/fail-next"
"$s/review-lanes" "$r/docs/work/f/index.md" HEAD >/dev/null 2>&1 || true
rm -f "$d/fail-next" "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] && ! grep -q 'reused=' <<<"$out" || bad "reused older ancestor pass after newer fail on docs-only HEAD (rc=$rc): $out"

[ $fail = 0 ] && echo "OK review-lanes-reuse-test"
exit $fail
