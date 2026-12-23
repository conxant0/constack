#!/usr/bin/env bash
# wf-test.sh: runs wf against small index, spec, and review fixtures. Prints FAIL lines, exit 1 on any.
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$d"' EXIT
. "$(dirname "$0")/lib-fixture.sh"
fail=0

index() {
  local f=$d/$1.md; shift
  { printf '# X: build index\n\nBranch: b\nBase: origin/main\nTest command: `true`\n\n'
    printf '| Part | Title | Blocked by | Status |\n|---|---|---|---|\n'
    printf '%s\n' "$@"; printf '\n## Rulings\n'; } > "$f"
}
expect() {
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$wf" "$@" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}

index mixed '| P1 | a | none | done abc123 |' '| P2 | b | P1 | todo |' \
  '| P3 | c | P1, P2 | todo |' '| P4 | d `x` | none | todo |' '| F01 | e | none | doing |'
expect "runnable after done blockers" 0 $'P2\nP4' frontier "$d/mixed.md"

index alldone '| P1 | a | none | done abc |' '| P2 | b | P1 | done def |'
expect "all done" 0 "all done" frontier "$d/alldone.md"

index stuck '| P1 | a | none | blocked: review |' '| P2 | b | P1 | todo |'
expect "stuck" 1 $'P1 blocked: review\nP2 todo' frontier "$d/stuck.md"

index unknown '| P1 | a | P9 | todo |'
expect "unknown blocker" 2 "$d/unknown.md:9: P1 blocked by unknown part P9" frontier "$d/unknown.md"

index empty
expect "no rows" 2 "$d/empty.md: no part rows" frontier "$d/empty.md"

# set / done / ruling edit the index and commit only it
r=$d/repo; git init -q "$r"; git -C "$r" config user.email t@t; git -C "$r" config user.name t
index ledger '| P1 | a | none | todo |' '| P2 | b `x|y` | P1 | todo |'
cp "$d/ledger.md" "$r/index.md"; echo dirty > "$r/other"; git -C "$r" add . ; git -C "$r" commit -qm init
echo more >> "$r/other"
check() {
  [ "$2" = "$3" ] || { printf 'FAIL %s: got %s, want %s\n' "$1" "$2" "$3"; fail=1; }
}
expect "set doing" 0 "" set "$r/index.md" P1 doing
check "set row" "$(grep '^| P1' "$r/index.md")" "| P1 | a | none | doing |"
check "set commit" "$(git -C "$r" log -1 --format=%s)" "docs(build): P1 doing"
check "other file left alone" "$(git -C "$r" status --porcelain)" " M other"
sha=$(git -C "$r" rev-parse HEAD)
expect "done" 0 "" done "$r/index.md" P2 "$sha"
check "done row (pipe in title)" "$(grep '^| P2' "$r/index.md")" "| P2 | b \`x|y\` | P1 | done ${sha:0:8} |"
check "done commit" "$(git -C "$r" log -1 --format=%s)" "docs(build): P2 done"
expect "ruling" 0 "" ruling "$r/index.md" "P1: kept, because"
check "ruling line" "$(tail -n 1 "$r/index.md")" "- $(date +%F), P1: kept, because"
expect "bad status" 2 "bad status: finished (todo, doing, blocked: <reason>; use wf done for done)" set "$r/index.md" P1 finished
expect "unknown id" 2 "$r/index.md: no part P9" set "$r/index.md" P9 doing
expect "bad sha" 2 "not a commit: deadbeef" done "$r/index.md" P1 deadbeef

# check-spec: structural checks
spec() {
  printf '# X\n\nStatus: approved\nBranch: b\nBase: origin/main\nDate: 2026-10-26\n\n## User stories\n\n### US-1 One\n\n- US-1.AC1: Given a, when b, then c.\n- US-1.AC1b: Given a, when b, then d.\n- US-1.AC2: Given a, when b, then e.\n\n### US-2 Two\n\n- US-2.AC1: Given a, when b, then the docs/work index updates.\n\n## Out of Scope\n\n- y (later)\n\n## Manual check\n\n1. z\n' > "$d/$1.md"
  [ -z "${2:-}" ] || sedi "$2" "$d/$1.md"
}
spec sgood
expect "check-spec clean" 0 "" check-spec "$d/sgood.md"
spec snostatus '/^Status:/d'
expect "spec missing Status" 1 "$d/snostatus.md:1: missing \"Status: draft|approved\" line" check-spec "$d/snostatus.md"
spec sgap 's/US-1.AC2:/US-1.AC4:/'
perl -i -pe 's{^(- US-1\.AC4:.*)$}{$1\n- US-1.AC10: Given a, when b, then g.}' "$d/sgap.md"
expect "AC gap (retired numbers) passes" 0 "" check-spec "$d/sgap.md"
spec sorder
perl -i -pe 's{^(- US-1\.AC2:.*)$}{- US-1.AC3: Given a, when b, then g.\n$1}' "$d/sorder.md"
expect "AC lower than the one above" 1 "$d/sorder.md:15: US-1.AC2 out of order, must be above AC3. Fix: number it above AC3 and never reuse a retired number." check-spec "$d/sorder.md"
spec srepeat 's/US-1.AC2:/US-1.AC1:/'
expect "AC repeated" 1 "$d/srepeat.md:14: US-1.AC1 appears twice
$d/srepeat.md:14: US-1.AC1 out of order, must be above AC1. Fix: number it above AC1 and never reuse a retired number." check-spec "$d/srepeat.md"
spec sstory 's/### US-2 Two/### US-3 Two/;s/US-2.AC1/US-3.AC1/'
expect "story out of order" 1 "$d/sstory.md:16: US-3 out of order, want US-2 here" check-spec "$d/sstory.md"
spec sgwt 's/Given a, when b, then e/When b, then e/'
expect "AC not Given/when/then" 1 "$d/sgwt.md:14: US-1.AC2 is not Given / when / then" check-spec "$d/sgwt.md"
spec sopen 's/^- y (later)/- OPEN: which y?/'
expect "OPEN when approved" 1 "$d/sopen.md:22: OPEN: in an approved spec" check-spec "$d/sopen.md"
spec sdraft 's/^- y (later)/- OPEN: which y?/;s/Status: approved/Status: draft/'
expect "OPEN fine in a draft" 0 "" check-spec "$d/sdraft.md"
spec sempty '/^1\. z/d'
expect "empty Manual check" 1 "$d/sempty.md:24: section \"## Manual check\" is empty" check-spec "$d/sempty.md"

# gate
g=$d/gate; mkdir -p "$g"
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: origin/main\nTest command: `true`\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | todo |\n| P2 | b | P1 | todo |\n\n## Rulings\n' > "$g/index.md"
spec gs 's/^Branch: b/Branch: feature\/x/'; cp "$d/gs.md" "$g/spec.md"
git -C "$g" init -q -b feature/x; git -C "$g" config user.email t@t; git -C "$g" config user.name t
mkdir -p "$g/venv" && echo x > "$g/venv/x" && printf 'venv/\n' > "$g/.gitignore"
printf 'venv/\n' > "$g/.worktreeinclude"
git -C "$g" add -A; git -C "$g" commit -qm init
expect "gate clean" 0 "" gate "$g/index.md"
git -C "$g" checkout -qb other
expect "gate wrong branch" 1 "$g/index.md:4: on branch other, want feature/x" gate "$g/index.md"
git -C "$g" checkout -q feature/x; echo y >> "$g/spec.md"
expect "gate dirty" 1 "$(cd "$g" && pwd -P): uncommitted changes (git status --porcelain is not empty)" gate "$g/spec.md"
git -C "$g" checkout -q -- spec.md
expect "gate --final not done" 1 "$g/index.md:1: not every part is done. Fix: run /direct docs/work/x/spec.md to build the parts still to do, then /final-review docs/work/x/spec.md." gate "$g/spec.md" --final
sedi 's/| todo |/| done abc |/' "$g/index.md"; git -C "$g" commit -qam done
expect "gate --final all done" 0 "" gate "$g/spec.md" --final
expect "gate --direct approved" 0 "" gate "$g/spec.md" --direct
sedi 's/^Status: approved/Status: draft/' "$g/spec.md"; git -C "$g" commit -qam draft
expect "gate --direct draft" 1 "$g/spec.md:3: Status is draft, /direct needs approved. Fix: answer every OPEN: line, set Status: approved, commit, re-run." gate "$g/spec.md" --direct
expect "gate bad mode" 2 "usage: wf gate <spec|index.md> [--final|--direct]" gate "$g/spec.md" --nope

# check-review: structural checks
v=$d/rev; mkdir -p "$v/docs/work/x" "$v/src"; git -C "$v" init -q -b main; git -C "$v" config user.email t@t; git -C "$v" config user.name t
spec vspec; cp "$d/vspec.md" "$v/docs/work/x/spec.md"; echo a > "$v/src/a.py"; git -C "$v" add -A; git -C "$v" commit -qm base
echo b > "$v/src/a.py"; git -C "$v" commit -qam work; end=$(git -C "$v" rev-parse HEAD)
review() {
  printf '# X: final review\n\nVerdict: PASS\nSpec: docs/work/x/spec.md\nRange: main...%s\nMode: full\nDate: 2026-11-21\n\n## Missing proof\n\nnone\n\n## Full suite\n\n`true`: pass\n\n## Out of Scope\n\nnone.\n\n## Security\n\nnone.\n\n## Behaviour\n\nnone\n\n## Verify\n\nnot run: no verify skill\n\n## Fix lines\n\nnone\n\n## OPEN\n\nnone.\n' "$end" > "$v/docs/work/x/review.md"
  [ -z "$1" ] || sedi "$1" "$v/docs/work/x/review.md"
}
R=$v/docs/work/x/review.md
review ""; expect "check-review clean PASS" 0 "" check-review "$R"
git -C "$v" add -A; git -C "$v" commit -qm "docs(review): x pass"
expect "check-review: review commit after the range is fine" 0 "" check-review "$R"
review '/^## Missing proof/{n;n;s/none/US-2.AC1: no test or verify proof/;}'
expect "check-review: PASS with missing proof" 1 "$R:11: Missing proof is not none, but Verdict is PASS. Fix: set Verdict: FAIL and fix the missing proofs." check-review "$R"
review '/^## Fix lines/,$d'
expect "check-review: older review with no Fix lines or OPEN" 0 "" check-review "$R"
review '/^## Fix lines/{n;n;s/none/F01 a: fixes US-1.AC2/;}'
expect "check-review: PASS with fix lines" 1 "$R:35: Fix lines is not none, but Verdict is PASS. Fix: set Verdict: FAIL." check-review "$R"
review '/^## OPEN/{n;n;s/none./Should x be y?/;}'
expect "check-review: PASS with OPEN" 1 "$R:39: OPEN is not none, but Verdict is PASS. Fix: set Verdict: FAIL and escalate OPEN items to the user." check-review "$R"
review 's/^Verdict: PASS/Verdict: PASS (overruled by hand: J 2026-11-21)/;/^## OPEN/{n;n;s/none./Should x be y?/;}'
expect "check-review: overruled PASS may keep OPEN" 0 "" check-review "$R"
review 's/^not run: no verify skill/US-1.AC1: fail, got 3/'
expect "check-review: PASS with verify fail" 1 "$R:31: Verify row says fail, but Verdict is PASS. Fix: set Verdict: FAIL and handle the failure or OPEN item." check-review "$R"
review ""; git -C "$v" add -A; git -C "$v" commit -q --allow-empty -m "docs(review): again"; echo c > "$v/src/a.py"; git -C "$v" commit -qam later
expect "check-review: stale PASS" 1 "$R:5: src/a.py changed since the Range end ${end:0:9}. Fix: re-run /final-review docs/work/x/spec.md (a delta run covers only these)." check-review "$R"
expect "check-review: explicit head" 0 "" check-review "$R" HEAD~1
review 's/^Range: main\.\.\..*/Range: main...HEAD/'
expect "check-review: Range end HEAD" 1 "$R:5: Range end HEAD is not a commit sha. Fix: write Range: <BASE>...<HEAD sha> with the sha the review ran at." check-review "$R"
git -C "$v" checkout -q -f -b rebased "$end~1"; echo z > "$v/src/z.py"; git -C "$v" add src/z.py; git -C "$v" commit -qm rebased; review ""
expect "check-review: rebased branch" 1 "$R:5: Range end ${end:0:9} is not an ancestor of HEAD. Fix: re-run /final-review docs/work/x/spec.md at this branch." check-review "$R"
git -C "$v" checkout -q -f main
review 's/^Verdict: PASS/Verdict: FAIL/'
expect "check-review: FAIL with nothing to do" 1 "$R:3: Verdict is FAIL, but Fix lines and OPEN are both none. Fix: list the fix items or OPEN questions.
$R:5: src/a.py changed since the Range end ${end:0:9}. Fix: re-run /final-review docs/work/x/spec.md (a delta run covers only these)." check-review "$R"
review 's/^Verdict: PASS/Verdict: FAIL/;/^## Fix lines/{n;n;s/none/F01 a: fixes US-1.AC2/;}'
expect "check-review: FAIL with fix line, fresh" 0 "" check-review "$R" HEAD~1
review 's/^Spec: .*/Spec: none/'
expect "check-review: diff-only PASS (Spec: none)" 0 "" check-review "$R" HEAD~1
expect "check-review: diff-only stale PASS" 1 "$R:5: src/a.py changed since the Range end ${end:0:9}. Fix: re-run /final-review (a delta run covers only these)." check-review "$R"
review '/^Spec:/d'
expect "check-review: missing Spec line" 1 "$R:1: Spec: (none) cannot be read from $v. Fix: set Spec: to the spec path from the repo root, or \"none\" for a diff-only review." check-review "$R" HEAD~1

# wf base
b=$d/base; git init -q -b main "$b"; git -C "$b" commit -q --allow-empty -m x
git -C "$b" update-ref refs/remotes/origin/main HEAD
here=$PWD; cd "$b" || exit 1
expect "base: nothing set" 2 "wf base: no base branch: constack.base is unset and origin/HEAD is missing. Fix: git config constack.base <branch>, or git remote set-head origin --auto" base
git -C "$b" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
expect "base: origin/HEAD" 0 $'origin/main\nwf base: from origin/HEAD (git config constack.base <branch> overrides it)' base
git -C "$b" config constack.base staging
expect "base: constack.base" 0 $'origin/staging\nwf base: from git config constack.base' base
git -C "$b" config constack.base origin/staging
expect "base: constack.base with origin/" 0 $'origin/staging\nwf base: from git config constack.base' base
expect "base: extra arg" 2 "usage: wf base" base x
cd "$here" || exit 1

[ $fail = 0 ] && echo "wf: all tests pass"; exit $fail
