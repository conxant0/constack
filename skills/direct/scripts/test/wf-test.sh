#!/usr/bin/env bash
# wf-test.sh: runs wf against small index fixtures. Prints FAIL lines, exit 1 on any.
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$(dirname "$0")/lib-fixture.sh"
fail=0

index() { # index <name> <rows...>: write a minimal index.md with those table rows
  local f=$d/$1.md; shift
  { printf '# X: build index\n\nBranch: b\nBase: origin/main\nTest command: `true`\n\n'
    printf '| Ticket | Title | Blocked by | Status |\n|---|---|---|---|\n'
    printf '%s\n' "$@"; printf '\n## Rulings\n'; } > "$f"
}
expect() { # expect <name> <exit> <output> <wf args...>
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$wf" "$@" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}

index mixed '| T01 | a | none | done abc123 |' '| T02 | b | T01 | todo |' \
  '| T03 | c | T01, T02 | todo |' '| T04 | d `x` | none | todo |' '| F01 | e | none | doing |'
expect "runnable after done blockers" 0 $'T02\nT04' frontier "$d/mixed.md"

index alldone '| T01 | a | none | done abc |' '| T02 | b | T01 | done def |'
expect "all done" 0 "all done" frontier "$d/alldone.md"

index stuck '| T01 | a | none | blocked: review |' '| T02 | b | T01 | todo |'
expect "stuck" 1 $'T01 blocked: review\nT02 todo' frontier "$d/stuck.md"

index unknown '| T01 | a | T09 | todo |'
expect "unknown blocker" 2 "$d/unknown.md:9: T01 blocked by unknown ticket T09" frontier "$d/unknown.md"

index empty
expect "no rows" 2 "$d/empty.md: no ticket rows" frontier "$d/empty.md"

# set / done / ruling edit the index and commit only it
r=$d/repo; git init -q "$r"; git -C "$r" config user.email t@t; git -C "$r" config user.name t
index ledger '| T01 | a | none | todo |' '| T02 | b `x|y` | T01 | todo |'
cp "$d/ledger.md" "$r/index.md"; echo dirty > "$r/other"; git -C "$r" add . ; git -C "$r" commit -qm init
echo more >> "$r/other"
check() { # check <name> <want>: compare <want> with the last line of a command's output
  [ "$2" = "$3" ] || { printf 'FAIL %s: got %s, want %s\n' "$1" "$2" "$3"; fail=1; }
}
expect "set doing" 0 "" set "$r/index.md" T01 doing
check "set row" "$(grep '^| T01' "$r/index.md")" "| T01 | a | none | doing |"
check "set commit" "$(git -C "$r" log -1 --format=%s)" "docs(build): T01 doing"
check "other file left alone" "$(git -C "$r" status --porcelain)" " M other"
sha=$(git -C "$r" rev-parse HEAD)
expect "done" 0 "" done "$r/index.md" T02 "$sha"
check "done row (pipe in title)" "$(grep '^| T02' "$r/index.md")" "| T02 | b \`x|y\` | T01 | done ${sha:0:8} |"
check "done commit" "$(git -C "$r" log -1 --format=%s)" "docs(build): T02 done"
expect "ruling" 0 "" ruling "$r/index.md" "T01: kept, because"
check "ruling line" "$(tail -n 1 "$r/index.md")" "- $(date +%F), T01: kept, because"
expect "bad status" 2 "bad status: finished (todo, doing, blocked: <reason>; use wf done for done)" set "$r/index.md" T01 finished
expect "unknown id" 2 "$r/index.md: no ticket T09" set "$r/index.md" T09 doing
expect "bad sha" 2 "not a commit: deadbeef" done "$r/index.md" T01 deadbeef

plan() { # plan <dir>: spec with 2 ACs; index with T01, T02 (blocked by T01); a ticket file each
  mkdir -p "$1/tickets"
  printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: b\nBase: origin/main\nTest command: `true`\n\n| Ticket | Title | Blocked by | Status |\n|---|---|---|---|\n| T01 | a | none | todo |\n| T02 | b | T01 | todo |\n\n## Rulings\n' > "$1/index.md"
  printf '# Spec\n\n- US-1.AC1: Given a, when b, then c.\n- US-1.AC2b: Given d, when e, then f.\n' > "$1/spec.md"
  ticket "$1/tickets/T01-t.md" none US-1.AC1 'Given a, when b, then c.'
  ticket "$1/tickets/T02-t.md" T01 US-1.AC2b 'Given d, when e, then f.'
}
ticket() { # ticket <file> <blocked by> <ac id> <ac text>
  { printf '# T t\n\nSpec: docs/work/x/spec.md\nBlocked by: %s\n\n' "$2"
    printf '## Delivers\n\n- %s: %s\n\n## Files\n\n- modify: `src/shared.py`\n\n## Interfaces\n\n- x\n\n## Tests\n\n### %s\nFile: t.py\n\n' "$3" "$4" "$3"
    for s in Approach Constraints Verify "Out of scope"; do printf '## %s\n\n- x\n\n' "$s"; done; } > "$1"
}

# check-spec: a clean spec, then one broken copy per rule
spec() { # spec <name> [sed script]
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
expect "AC lower than the one above" 1 "$d/sorder.md:15: US-1.AC2 out of order, must be above AC3. Fix: number it above AC3 and below the next AC; never reuse a retired number, since commits already carry it." check-spec "$d/sorder.md"
spec srepeat 's/US-1.AC2:/US-1.AC1:/'
expect "AC repeated" 1 "$d/srepeat.md:14: US-1.AC1 appears twice
$d/srepeat.md:14: US-1.AC1 out of order, must be above AC1. Fix: number it above AC1 and below the next AC; never reuse a retired number, since commits already carry it." check-spec "$d/srepeat.md"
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
spec spath 's/then e\./then src\/app\/main.py changes./'
expect "file path" 1 "$d/spath.md:14: file path (rule 4: no file paths)" check-spec "$d/spath.md"

g=$d/gate; plan "$g"; sedi 's/^Branch: b/Branch: feature\/x/' "$g/index.md"; printf 'Branch: feature/x\n' >> "$g/spec.md"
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

spec gs 's/^Branch: b/Branch: feature\/x/'; cp "$d/gs.md" "$g/s.md"; git -C "$g" add s.md; git -C "$g" commit -qm spec
expect "gate --direct 4 ACs" 0 "" gate "$g/s.md" --direct
expect "gate --task 4 ACs" 1 "$g/s.md:1: 4 ACs, a one-line task takes at most 3 for /direct. Fix: use the grilled path (/grill-me, /spec, then /direct $g/s.md)." gate "$g/s.md" --task
sed '/US-1.AC1b:/d' "$g/s.md" > "$g/s3.md"; git -C "$g" add s3.md; git -C "$g" commit -qm three
expect "gate --task 3 ACs" 0 "" gate "$g/s3.md" --task
sedi 's/^Status: approved/Status: draft/' "$g/s.md"; git -C "$g" commit -qam draft
expect "gate --task draft" 1 "$g/s.md:3: Status is draft, /direct needs approved. Fix: answer every OPEN: line, set Status: approved, commit, re-run.
$g/s.md:1: 4 ACs, a one-line task takes at most 3 for /direct. Fix: use the grilled path (/grill-me, /spec, then /direct $g/s.md)." gate "$g/s.md" --task
sed 's/^Status: approved/Status: draft/' "$g/s3.md" > "$g/s3d.md"; git -C "$g" add s3d.md; git -C "$g" commit -qm "three, draft"
expect "gate --task draft 3 ACs" 1 "$g/s3d.md:3: Status is draft, /direct needs approved. Fix: answer every OPEN: line, set Status: approved, commit, re-run." gate "$g/s3d.md" --task
expect "gate --direct draft" 1 "$g/s.md:3: Status is draft, /direct needs approved. Fix: answer every OPEN: line, set Status: approved, commit, re-run." gate "$g/s.md" --direct
sedi 's/^Status: draft/Status: approved/;s/Given a, when b, then e/When b, then e/' "$g/s.md"; git -C "$g" commit -qam gwt
expect "gate --direct check-spec" 1 "$g/s.md:14: US-1.AC2 is not Given / when / then
$g/s.md:1: wf check-spec failed (lines above). Fix: correct each line in the spec, commit, re-run." gate "$g/s.md" --direct
sedi 's/When b, then e/Given a, when b, then e/' "$g/s.md"
perl -i -pe 's{^(- US-2\.AC1:.*)$}{$1\n- US-2.AC2: Given a, when b, then f.\n- US-2.AC3: Given a, when b, then g.\n- US-2.AC3b: Given a, when b, then h.}' "$g/s.md"; git -C "$g" commit -qam seven
expect "gate --direct 7 ACs" 0 "" gate "$g/s.md" --direct
expect "gate bad mode" 2 "usage: wf gate <spec|index.md> [--final|--direct|--task]" gate "$g/s.md" --nope
expect "gate old mode name" 2 "usage: wf gate <spec|index.md> [--final|--direct|--task]" gate "$g/s.md" --quick

c=$d/scope; mkdir -p "$c"; git -C "$c" init -q -b main; git -C "$c" config user.email t@t; git -C "$c" config user.name t
echo a > "$c/README"; git -C "$c" add -A; git -C "$c" commit -qm base
plan "$c/docs/work/x"; sedi 's/^Base: .*/Base: main/' "$c/docs/work/x/index.md"
printf '\n## Parts\n\n- T01: US-1.AC1; files: src/shared.py\n- T02: US-1.AC2b; files: src/shared.py, lib/\n' >> "$c/docs/work/x/index.md"
git -C "$c" checkout -qb feature/x; mkdir -p "$c/src" "$c/lib/deep"
echo x > "$c/src/shared.py"; echo x > "$c/lib/deep/m.py"; git -C "$c" add -A; git -C "$c" commit -qm work
expect "scope clean" 0 "" scope "$c/docs/work/x/index.md"
echo x > "$c/src/extra.py"; git -C "$c" add -A; git -C "$c" commit -qm extra
extra="$(printf '%s: changed, but no part lists it after files: in %s. Fix: add it after files: on the line of the part that changes it, or revert the change.' src/extra.py "$c/docs/work/x/index.md")"
expect "scope extra file" 1 "$extra" scope "$c/docs/work/x/index.md"
expect "scope explicit head" 0 "" scope "$c/docs/work/x/index.md" HEAD~1

# red: every spec AC, lettered ones included, has a test or proof commit
e=$d/red; mkdir -p "$e"; git -C "$e" init -q -b main; git -C "$e" config user.email t@t; git -C "$e" config user.name t
git -C "$e" commit -q --allow-empty -m base; spec redspec; sed 's/^Base: .*/Base: main/' "$d/redspec.md" > "$e/spec.md"
git -C "$e" add -A; git -C "$e" commit -qm "docs(spec): x"
git -C "$e" checkout -qb feature/x
for id in US-1.AC1 US-1.AC2 US-2.AC1; do git -C "$e" commit -q --allow-empty -m "test($id): red"; done
expect "red: lettered AC missing" 1 "$e/spec.md:13: US-1.AC1b has no \"test(US-1.AC1b): ...\" or \"proof(US-1.AC1b): ...\" commit in main..HEAD. Fix: commit its test as test(US-1.AC1b): <what it checks>, or its evidence as proof(US-1.AC1b): <what ran>." red "$e/spec.md"
git -C "$e" commit -q --allow-empty -m "test(US-1.AC1b): guard"
expect "red: guard counts" 0 "" red "$e/spec.md"
expect "red: explicit head" 1 "$e/spec.md:13: US-1.AC1b has no \"test(US-1.AC1b): ...\" or \"proof(US-1.AC1b): ...\" commit in main..HEAD~1. Fix: commit its test as test(US-1.AC1b): <what it checks>, or its evidence as proof(US-1.AC1b): <what ran>." red "$e/spec.md" HEAD~1
sedi 's/^Base: .*/Base: `main` (abc1234)/' "$e/spec.md" "$c/docs/work/x/index.md"
expect "red: annotated Base" 0 "" red "$e/spec.md"
p=$d/proof; mkdir -p "$p"; git -C "$p" init -q -b main; git -C "$p" config user.email t@t; git -C "$p" config user.name t
git -C "$p" commit -q --allow-empty -m base; sed 's/^Base: .*/Base: main/' "$d/redspec.md" > "$p/spec.md"
git -C "$p" add -A; git -C "$p" commit -qm "docs(spec): x"
git -C "$p" checkout -qb feature/x
for id in US-1.AC1 US-1.AC1b US-1.AC2; do git -C "$p" commit -q --allow-empty -m "test($id): x"; done
git -C "$p" commit -q --allow-empty -m "proof(US-2.AC1): works" -m 'Would fail if: 404'
pl=$(grep -n '^- US-2.AC1:' "$p/spec.md" | cut -d: -f1)
expect "red: a proof commit with no command line" 1 "$p/spec.md:$pl: US-2.AC1 has only proof commits whose body lacks a \"\$ <command>\" line or a \"Would fail if:\" line, in main..HEAD. Fix: commit its evidence again as proof(US-2.AC1): <what ran>, with a body holding \$ <command>, its output, and Would fail if: <what the output shows when the AC is false>." red "$p/spec.md"
git -C "$p" commit -q --allow-empty -m "proof(US-2.AC1): curl" -m '$ curl -s localhost/x
200 ok'
expect "red: a proof commit with no Would fail if line" 1 "$p/spec.md:$pl: US-2.AC1 has only proof commits whose body lacks a \"\$ <command>\" line or a \"Would fail if:\" line, in main..HEAD. Fix: commit its evidence again as proof(US-2.AC1): <what ran>, with a body holding \$ <command>, its output, and Would fail if: <what the output shows when the AC is false>." red "$p/spec.md"
git -C "$p" commit -q --allow-empty -m "proof(US-2.AC1): curl" -m '$ curl -s localhost/x
200 ok
Would fail if: 404'
expect "red: a full proof commit counts" 0 "" red "$p/spec.md"
expect "scope: annotated Base" 1 "$extra" scope "$c/docs/work/x/index.md"

# check-review: a PASS review agrees with itself, the spec and HEAD; a FAIL review names fix tickets or OPEN items
v=$d/rev; mkdir -p "$v/docs/work/x" "$v/src"; git -C "$v" init -q -b main; git -C "$v" config user.email t@t; git -C "$v" config user.name t
spec vspec; cp "$d/vspec.md" "$v/docs/work/x/spec.md"; echo a > "$v/src/a.py"; git -C "$v" add -A; git -C "$v" commit -qm base
echo b > "$v/src/a.py"; git -C "$v" commit -qam work; end=$(git -C "$v" rev-parse HEAD)
review() { # review <sed script or ""> : write review.md for the clean PASS case, then apply the edit
  printf '# X: final review\n\nVerdict: PASS\nSpec: docs/work/x/spec.md\nRange: main...%s\nMode: full\nDate: 2026-11-21\n\n## Acceptance criteria\n\n| AC | Red commit | Test checks the AC | Note |\n|---|---|---|---|\n| US-1.AC1, AC1b | abc | yes | |\n| US-1.AC2 | def (guard) | yes | |\n| US-2.AC1 | none | n/a | manual check |\n\n## Full suite\n\n`true`: pass\n\n## Out of Scope\n\nnone.\n\n## Structure\n\n`wf size`: none\nnone\n\n## Security\n\nnone.\n\nSafe because: x. Proof: `y` -> ok\n\n## Behaviour\n\nnone\n\n### Notes\n\nnone\n\n## Verify\n\nnot run: no verify skill\n\n## Fix lines\n\nnone\n\n## OPEN\n\nnone.\n' "$end" > "$v/docs/work/x/review.md"
  [ -z "$1" ] || sedi "$1" "$v/docs/work/x/review.md"
}
R=$v/docs/work/x/review.md
review ""; expect "check-review clean PASS" 0 "" check-review "$R"
git -C "$v" add -A; git -C "$v" commit -qm "docs(review): x pass"
expect "check-review: review commit after the range is fine" 0 "" check-review "$R"
review '/^## Acceptance criteria/,/^## Full suite/{/^## Full suite/!d;}'
expect "check-review: a PASS review without an AC table" 0 "" check-review "$R"
RED='s/^## Acceptance criteria$/## Missing proof/;/^|---/d;/^| AC /d;/^| US-1/d'
review "$RED;s/^| US-2.AC1 .*/US-2.AC1: no test or proof commit/"
expect "check-review: a PASS review that lists a missing proof" 1 "$R:11: Missing proof is not none, but Verdict is PASS. Fix: set Verdict: FAIL and write a fix line listing each AC named there (step 7)." check-review "$R"
review "$RED;s/^| US-2.AC1 .*/none/"
expect "check-review: a PASS review whose Missing proof is none" 0 "" check-review "$R"
review '/^## Fix lines/,$d'
expect "check-review: older review with no Fix lines or OPEN section" 0 "" check-review "$R"
review 's/^`true`: pass/`true`: fail (2 baseline)/;/^## Fix lines/{n;n;s/none/F01 a: fixes US-1.AC2/;}'
expect "check-review: baseline suite fail is not judged; fix tickets are" 1 "$R:50: Fix lines is not none, but Verdict is PASS. Fix: set Verdict: FAIL (step 7 builds them)." check-review "$R"
review '/^## OPEN/{n;n;s/none./Should x be y?/;}'
expect "check-review: PASS with OPEN" 1 "$R:54: OPEN is not none, but Verdict is PASS. Fix: set Verdict: FAIL and stop: OPEN items are the user's (step 7)." check-review "$R"
review 's/^Verdict: PASS/Verdict: PASS (overruled by hand: J 2026-11-21)/;/^## OPEN/{n;n;s/none./Should x be y?/;}'
expect "check-review: overruled PASS may keep OPEN" 0 "" check-review "$R"
review 's/^not run: no verify skill/US-1.AC1: fail, got 3/'
expect "check-review: PASS with a verify fail" 1 "$R:46: Verify row says fail, but Verdict is PASS. Fix: set Verdict: FAIL and write an F ticket citing this row (step 7)." check-review "$R"
review ""; git -C "$v" add -A; git -C "$v" commit -q --allow-empty -m "docs(review): again"; echo c > "$v/src/a.py"; git -C "$v" commit -qam later
expect "check-review: stale PASS" 1 "$R:5: src/a.py changed since the Range end ${end:0:9}. Fix: re-run /final-review docs/work/x/spec.md (a delta run covers only these)." check-review "$R"
expect "check-review: explicit head" 0 "" check-review "$R" HEAD~1
review 's/^Verdict: PASS/Verdict: FAIL/;/^## Fix lines/{n;n;s/none/F01 a: fixes US-1.AC2/;}'
expect "check-review: stale FAIL names the files too" 1 "$R:5: src/a.py changed since the Range end ${end:0:9}. Fix: re-run /final-review docs/work/x/spec.md (a delta run covers only these)." check-review "$R"
review 's/^Range: main\.\.\..*/Range: main...HEAD/'
expect "check-review: Range end HEAD" 1 "$R:5: Range end HEAD is not a commit sha. Fix: write Range: <BASE>...<HEAD sha> with the sha the review ran at." check-review "$R"
git -C "$v" checkout -q -f -b rebased "$end~1"; echo z > "$v/src/z.py"; git -C "$v" add src/z.py; git -C "$v" commit -qm rebased; review ""
expect "check-review: rebased branch" 1 "$R:5: Range end ${end:0:9} is not an ancestor of HEAD. Fix: re-run /final-review docs/work/x/spec.md at this branch." check-review "$R"
git -C "$v" checkout -q -f main
review 's/^Verdict: PASS/Verdict: FAIL/'
expect "check-review: FAIL with nothing to do" 1 "$R:3: Verdict is FAIL, but Fix lines and OPEN are both none. Fix: list the F lines step 7 writes, or the OPEN items for the user.
$R:5: src/a.py changed since the Range end ${end:0:9}. Fix: re-run /final-review docs/work/x/spec.md (a delta run covers only these)." check-review "$R"
review 's/^Verdict: PASS/Verdict: FAIL/;/^## Fix lines/{n;n;s/none/F01 a: fixes US-1.AC2/;}'
expect "check-review: FAIL with a ticket, fresh" 0 "" check-review "$R" HEAD~1
review 's/^Spec: .*/Spec: none/'
expect "check-review: diff-only PASS (Spec: none)" 0 "" check-review "$R" HEAD~1
expect "check-review: diff-only stale PASS" 1 "$R:5: src/a.py changed since the Range end ${end:0:9}. Fix: re-run /final-review (a delta run covers only these)." check-review "$R"
git -C "$v" checkout -q -f rebased; review 's/^Spec: .*/Spec: none/'
expect "check-review: diff-only rebased branch" 1 "$R:5: Range end ${end:0:9} is not an ancestor of HEAD. Fix: re-run /final-review at this branch." check-review "$R"
git -C "$v" checkout -q -f main
review '/^Spec:/d'
expect "check-review: missing Spec line" 1 "$R:1: Spec: (none) cannot be read from $v. Fix: set Spec: to the spec path from the repo root, or \"none\" for a diff-only review." check-review "$R" HEAD~1

# wf base: constack.base wins, else origin/HEAD, else exit 2 with a Fix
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

en=$d/entry; mkdir -p "$en/docs/x"; printf '# X\n' > "$en/docs/x/spec.md"
cd "$en" || exit 1
expect "entry: existing spec" 0 "spec" entry 'docs/x/spec.md'
expect "entry: quoted task" 0 "task" entry '"fix notes.md typo"'
expect "entry: missing .md file" 1 "wf entry: docs/x/nope.md is not a file. Fix: correct the path, or quote a one-line task (\"<task>\")." entry 'docs/x/nope.md'
afk="wf entry: a one-line task cannot run AFK. Fix: a one-line task needs the owner's approval, so run it attended or pass an approved spec."
expect "entry: task then AFK" 1 "$afk" entry '"fix notes.md typo" AFK'
expect "entry: task, slug, AFK" 1 "$afk" entry '"fix notes.md typo" notes-typo AFK'
expect "entry: unquoted task ending AFK" 1 "$afk" entry 'fix the *.md links AFK'
expect "entry: unquoted AFK not last" 0 "task" entry 'fix the AFK loop docs'
expect "entry: unclosed quote AFK not last" 0 "task" entry '"fix the AFK loop docs'
expect "entry: AFK inside the quotes" 0 "task" entry '"run the AFK loop docs"'
none="wf entry: no argument. Fix: give the path of an approved spec or a quoted one-line task (\"<task>\")."
expect "entry: no argv" 1 "$none" entry
expect "entry: empty string" 1 "$none" entry ''
expect "entry: whitespace only" 1 "$none" entry '   '
expect "entry: empty quotes" 1 "$none" entry '""'
expect "entry: two argv" 2 "usage: wf entry '<raw argument>'" entry docs/x/spec.md AFK
expect "entry: spec then AFK" 0 "spec" entry 'docs/x/spec.md AFK'
expect "entry: quoted task starting with an existing file" 0 "task" entry '"docs/x/spec.md needs a heading"'
expect "entry: quoted task starting with a missing .md" 0 "task" entry '"notes.md is missing a heading"'
expect "entry: space after the opening quote" 0 "task" entry '" fix the login typo"'
expect "entry: quoted task starting with a file, then AFK" 1 "$afk" entry '"docs/x/spec.md needs a heading" AFK'
cd "$here" || exit 1

[ $fail = 0 ] && echo "OK wf-test"
exit $fail
