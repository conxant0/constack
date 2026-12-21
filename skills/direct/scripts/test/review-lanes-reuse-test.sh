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

git -C "$r" mv app.sh docs/work/f/app.sh
git -C "$r" commit -qm 'move code into docs/work'
rm -f "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark" ] && ! grep -q 'reused=' <<<"$out" || bad "git mv into docs/work reused previous pass (rc=$rc): $out"

r2=$d/repo-tsv
mkdir -p "$r2/docs/work/f"
git -C "$r2" init -q -b main
git -C "$r2" config user.email t@t
git -C "$r2" config user.name t
mark2=$d/ran2
cat > "$r2/run.sh" <<EOF
#!/usr/bin/env bash
echo ran >> "$mark2"
EOF
printf 'Test command: `bash run.sh\t--smoke`\n' > "$r2/docs/work/f/index.md"
git -C "$r2" add -A
git -C "$r2" commit -qm init
"$s/review-lanes" "$r2/docs/work/f/index.md" HEAD >/dev/null 2>&1
printf 'Test command: `bash run.sh`\n' > "$r2/docs/work/f/index.md"
git -C "$r2" commit -qam 'docs(build): full cmd'
rm -f "$mark2"
out=$("$s/review-lanes" --reuse "$r2/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark2" ] && ! grep -q 'reused=' <<<"$out" || bad "tab-suffixed command reused for prefix command (rc=$rc): $out"

r3=$d/repo-inj
mkdir -p "$r3/docs/work/f"
git -C "$r3" init -q -b main
git -C "$r3" config user.email t@t
git -C "$r3" config user.name t
mark3=$d/ran3
cat > "$r3/run.sh" <<EOF
#!/usr/bin/env bash
echo ran >> "$mark3"
EOF
git -C "$r3" add -A
git -C "$r3" commit -qm init
sha3=$(git -C "$r3" rev-parse HEAD)
inj=$'true\n2026-01-01T00:00:00Z\t2026-01-01T00:00:01Z\t0\tclean-checkout\t'"$sha3"$'\tdirty: no\t0\t'"$r3"$'\tbash run.sh'
(cd "$r3" && "$s/review-lanes" --cmd "$inj" HEAD >/dev/null 2>&1)
log3=$(cd "$r3" && cd "$(git rev-parse --git-common-dir)" && pwd -P)/suite-runs.tsv
[ ! -f "$log3" ] || ! grep -q $'\tbash run.sh$' "$log3" || bad "newline in --cmd injected a suite-runs.tsv row"
printf '2026-01-01T00:00:00Z\t2026-01-01T00:00:01Z\t0\tclean-checkout\tHEAD\tdirty: no\t0\t%s\tbash run.sh\n' "$r3" >> "$log3"
rm -f "$mark3"
out=$(cd "$r3" && "$s/review-lanes" --reuse --cmd "bash run.sh" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark3" ] && ! grep -q 'reused=' <<<"$out" || bad "forged HEAD row or newline injection reused (rc=$rc): $out"

r4_orig=$d/repo-partial-orig
mkdir -p "$r4_orig/docs/work/f"
git -C "$r4_orig" init -q -b main
git -C "$r4_orig" config user.email t@t
git -C "$r4_orig" config user.name t
echo 'v1' > "$r4_orig/app.sh"
mark4=$d/ran4
cat > "$r4_orig/run.sh" <<EOF
#!/usr/bin/env bash
echo ran >> "$mark4"
EOF
printf 'Test command: `bash run.sh`\n' > "$r4_orig/docs/work/f/index.md"
git -C "$r4_orig" add -A
git -C "$r4_orig" commit -qm c1
o1=$(git -C "$r4_orig" rev-parse HEAD)
echo 'v2' > "$r4_orig/app.sh"
git -C "$r4_orig" commit -qam c2
git -C "$r4_orig" config uploadpack.allowFilter true
r4=$d/repo-partial
git clone -q --filter=tree:0 "file://$r4_orig" "$r4" 2>/dev/null
rm -rf "$r4_orig"
log4=$(cd "$r4" && cd "$(git rev-parse --git-common-dir)" && pwd -P)/suite-runs.tsv
printf '2026-01-01T00:00:00Z\t2026-01-01T00:00:01Z\t0\tclean-checkout\t%s\tdirty: no\t0\t%s\tbash run.sh\n' "$o1" "$r4" > "$log4"
rm -f "$mark4"
out=$("$s/review-lanes" --reuse "$r4/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ -f "$mark4" ] && ! grep -q 'reused=' <<<"$out" || bad "failed git diff still reused previous pass (rc=$rc): $out"

sub=$d/sub
mkdir -p "$sub"
git -C "$sub" init -q -b main
git -C "$sub" config user.email t@t
git -C "$sub" config user.name t
echo 'v1' > "$sub/lib.txt"
git -C "$sub" add -A
git -C "$sub" commit -qm sub1
sub_sha1=$(git -C "$sub" rev-parse HEAD)
r5=$d/repo-sub
mkdir -p "$r5/docs/work/f"
git -C "$r5" init -q -b main
git -C "$r5" config user.email t@t
git -C "$r5" config user.name t
git -C "$r5" -c protocol.file.allow=always submodule add -q "$sub" sub
git -C "$r5" config -f "$r5/.gitmodules" submodule.sub.ignore all
mark5=$d/ran5
cat > "$r5/run.sh" <<EOF
#!/usr/bin/env bash
echo ran >> "$mark5"
[ "\$(git rev-parse HEAD:sub)" = "$sub_sha1" ]
EOF
printf 'Test command: `bash run.sh`\n' > "$r5/docs/work/f/index.md"
git -C "$r5" add -A
git -C "$r5" commit -qm init
"$s/review-lanes" "$r5/docs/work/f/index.md" HEAD >/dev/null 2>&1 || bad "submodule initial run failed"
echo 'v2' > "$sub/lib.txt"
git -C "$sub" commit -qam sub2
git -C "$r5/sub" -c protocol.file.allow=always pull -q
git -C "$r5" add sub
git -C "$r5" commit -qm 'bump submodule'
rm -f "$mark5"
out=$("$s/review-lanes" --reuse "$r5/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 1 ] && [ -f "$mark5" ] && ! grep -q 'reused=' <<<"$out" || bad "submodule ignore=all bump reused previous pass (rc=$rc): $out"

r6=$d/repo-wti
mkdir -p "$r6/docs/work/f" "$r6/cache"
git -C "$r6" init -q -b main
git -C "$r6" config user.email t@t
git -C "$r6" config user.name t
echo 'cache/' > "$r6/.gitignore"
: > "$r6/.worktreeinclude"
touch "$r6/cache/marker"
cat > "$r6/run.sh" <<'EOF'
#!/usr/bin/env bash
[ -f cache/marker ]
EOF
printf 'Test command: `bash run.sh`\n' > "$r6/docs/work/f/index.md"
git -C "$r6" add -A
git -C "$r6" commit -qm init
echo 'cache/' > "$r6/.worktreeinclude"
"$s/review-lanes" "$r6/docs/work/f/index.md" HEAD >/dev/null 2>&1 || true
git -C "$r6" checkout -q -- .worktreeinclude
out=$("$s/review-lanes" --reuse "$r6/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 1 ] && ! grep -q 'reused=' <<<"$out" || bad "dirty .worktreeinclude poisoned clean reuse (rc=$rc): $out"

echo 'note' > "$r/docs/work/f/notes–1.md"
git -C "$r" add -A
git -C "$r" commit -qm 'docs(work): non-ascii filename'
rm -f "$mark"
out=$("$s/review-lanes" --reuse "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] && [ ! -f "$mark" ] && grep -q '^LANE clean: PASS reused=' <<<"$out" || bad "non-ASCII docs/work filename did not reuse (rc=$rc): $out"

[ $fail = 0 ] && echo "OK review-lanes-reuse-test"
exit $fail
