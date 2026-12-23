#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-fixture.sh"
export HOME=$d; unset XDG_CONFIG_HOME
ln -s "$s" "$d/installed"
wf() { "$d/installed/wf" "$@"; }
in_dir() { (cd "$1" && shift && wf "$@"); }

index() { # index <file> <table row>... [-- <Parts line>...]: rows start at line 10
  local f=$1; shift
  { printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: origin/main\nTest command: `true`\n\n'
    printf '| Part | Title | Blocked by | Status |\n|---|---|---|---|\n'
    while [ $# -gt 0 ] && [ "$1" != -- ]; do printf '%s\n' "$1"; shift; done
    printf '\n## Parts\n\n'; [ $# -lt 2 ] || { shift; printf '%s\n' "$@"; }
    printf '\n## Rulings\n'; } > "$f"
}
spec() { # spec <file> [<sed script>]
  printf '# X\n\nStatus: approved\nBranch: feature/x\nBase: origin/main\nDate: 2026-10-26\n\n## User stories\n\n### US-1 One\n\n- US-1.AC1: Given a, when b, then c.\n- US-1.AC1b: Given a, when b, then d.\n- US-1.AC2: Given a, when b, then e.\n\n### US-2 Two\n\n- US-2.AC1: Given a, when b, then the docs/work index updates.\n\n## Out of Scope\n\n- y (later)\n\n## Manual check\n\n1. z\n' > "$1"
  [ -z "${2:-}" ] || sedi "$2" "$1"
}

i=$d/i.md
index "$i" '| P1 | a | none | done abc123 |' '| P2 | b | P1 | todo |' '| P3 | c | P1, P2 | todo |' '| P4 | d `x` | none | todo |' '| F01 | e | none | doing |'
expect "frontier: runnable after done blockers" 0 $'P2\nP4' wf frontier "$i"
index "$i" '| P1 | a | none | done abc |' '| P2 | b | P1 | done def |'
expect "frontier: all done" 0 "all done" wf frontier "$i"
index "$i" '| P1 | a | none | blocked: review |' '| P2 | b | P1 | todo |'
expect "frontier: stuck" 1 $'P1 blocked: review\nP2 todo' wf frontier "$i"
index "$i" '| P1 | a | P9 | todo |'
expect "frontier: unknown blocker" 2 "$i:10: P1 blocked by unknown part P9" wf frontier "$i"
index "$i"
expect "frontier: no rows" 2 "$i: no part rows" wf frontier "$i"

r=$d/ledger; repo "$r"; i=$r/index.md
index "$i" '| P1 | a | none | todo |' '| P2 | b `x|y` | P1 | todo |'
echo clean > "$r/other"; save "$r"; echo dirty > "$r/other"
expect "set doing" 0 "" wf set "$i" P1 doing
same "set row" "$(grep '^| P1' "$i")" "| P1 | a | none | doing |"
same "set commit" "$(git -C "$r" log -1 --format=%s)" "docs(build): P1 doing"
same "set leaves other files alone" "$(git -C "$r" status --porcelain)" " M other"
sha=$(git -C "$r" rev-parse HEAD)
expect "done" 0 "" wf done "$i" P2 "$sha"
same "done row (pipe in title)" "$(grep '^| P2' "$i")" "| P2 | b \`x|y\` | P1 | done ${sha:0:8} |"
same "done commit" "$(git -C "$r" log -1 --format=%s)" "docs(build): P2 done"
expect "ruling" 0 "" wf ruling "$i" "P1: kept, because"
same "ruling line" "$(tail -n 1 "$i")" "- $(date +%F), P1: kept, because"
expect "set bad status" 2 "bad status: finished (todo, doing, blocked: <reason>; use wf done for done)" wf set "$i" P1 finished
expect "set unknown id" 2 "$i: no part P9" wf set "$i" P9 doing
expect "done bad sha" 2 "not a commit: deadbeef" wf done "$i" P1 deadbeef

check_spec() { # check_spec <name> <sed script> [<output, @ is the spec path>]
  spec "$d/s.md" "$2"
  expect "check-spec: $1" $(( $# > 2 )) "$(sed "s|@|$d/s.md|" <<<"${3:-}")" wf check-spec "$d/s.md"
}
check_spec "clean" ''
check_spec "missing Status" '/^Status:/d' '@:1: missing "Status: draft|approved" line'
check_spec "AC gaps (retired numbers) pass" 's/US-1.AC1b:/US-1.AC4:/;s/US-1.AC2:/US-1.AC10:/'
check_spec "AC lower than the one above" 's/US-1.AC1b:/US-1.AC3:/' '@:14: US-1.AC2 out of order, must be above AC3. Fix: number it above AC3 and never reuse a retired number.'
check_spec "AC repeated" 's/US-1.AC2:/US-1.AC1:/' '@:14: US-1.AC1 appears twice
@:14: US-1.AC1 out of order, must be above AC1. Fix: number it above AC1 and never reuse a retired number.'
check_spec "story out of order" 's/### US-2 Two/### US-3 Two/;s/US-2.AC1/US-3.AC1/' '@:16: US-3 out of order, want US-2 here'
check_spec "AC not Given/when/then" 's/Given a, when b, then e/When b, then e/' '@:14: US-1.AC2 is not Given / when / then'
check_spec "OPEN when approved" 's/^- y (later)/- OPEN: which y?/' '@:22: OPEN: in an approved spec'
check_spec "OPEN in a draft" 's/^- y (later)/- OPEN: which y?/;s/Status: approved/Status: draft/'
check_spec "empty Manual check" '/^1\. z/d' '@:24: section "## Manual check" is empty'
check_spec "removed AC with its reason" 's/US-1.AC2: .*/US-1.AC2: removed (the owner, 2026-12-01: no per-account list)./'
check_spec "removed AC with no reason" 's/US-1.AC2: .*/US-1.AC2: removed./' '@:14: US-1.AC2 is not Given / when / then'

parts() { # parts <name> <exit> <output, @ is the index> <row>... -- <Parts line>...
  local name=$1 rc=$2 want=$3; shift 3
  index "$d/index.md" "$@"
  printf -- '- US-1.AC%d: Given a, when b, then c.\n' 1 2 > "$d/spec.md"
  expect "parts: $name" "$rc" "$(sed "s|@|$d/index.md|g" <<<"$want")" wf parts "$d/index.md"
}
free=('| P1 | a | none | todo |' '| P2 | b | none | todo |')
chain=('| P1 | a | none | todo |' '| P2 | b | P1 | todo |')
folder='and neither is blocked by the other. Fix: give the folder to one part, or order the two (one blocked by the other).'
parts "AC in no part" 1 "$d/spec.md:2: US-1.AC2 is in no part. Fix: add it to a part under \"## Parts\" in @." "${chain[@]}" -- '- P1: US-1.AC1; files: a.sh' '- P2: none; files: b.sh'
parts "every AC once, file shared along the chain" 0 "" "${chain[@]}" -- '- P1: US-1.AC1; files: a.sh' '- P2: US-1.AC2; files: b.sh, a.sh'
parts "row and line mismatch" 1 '@:11: P2 has a row but no line under "## Parts". Fix: add "- P2: <AC ids>; files: <paths it owns>", or delete its row.
@:16: P3 has a line under "## Parts" but no row. Fix: add its row to the table, or delete the line.' "${chain[@]}" -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- P3: none; files: c.sh'
parts "AC under two open parts" 1 '@:16: US-1.AC1 is listed under P1 and P2. Fix: leave it in one of them.' "${chain[@]}" -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- P2: US-1.AC1; files: b.sh'
parts "file shared by unordered parts" 1 '@:17: P1 and P2 both list src/a.py, and neither is blocked by the other. Fix: give the file to one part, or order the two (one blocked by the other).' "${free[@]}" '| P3 | c | P2 | todo |' -- '- P1: US-1.AC1; files: src/a.py, tests/a.py' '- P2: US-1.AC2; files: `src/b.py`, src/a.py' '- P3: none; files: src/c.py'
parts "file shared across a longer chain" 0 "" "${chain[@]}" '| P3 | c | P2 | todo |' -- '- P1: US-1.AC1; files: a.py' '- P2: US-1.AC2; files: b.py' '- P3: none; files: a.py'
parts "folder, then a file inside it" 1 "@:16: P1 lists a/ and P2 lists a/foo.py, which is inside it, $folder" "${free[@]}" -- '- P1: US-1.AC1; files: a/' '- P2: US-1.AC2; files: a/foo.py'
parts "file, then the folder holding it" 1 "@:16: P2 lists a/ and P1 lists a/sub/x.py, which is inside it, $folder" "${free[@]}" -- '- P1: US-1.AC1; files: a/sub/x.py' '- P2: US-1.AC2; files: `a/`'
parts "folder and a file inside it, ordered" 0 "" "${chain[@]}" -- '- P1: US-1.AC1; files: a/' '- P2: US-1.AC2; files: a/foo.py'
parts "folder and a path that only starts with its name" 0 "" "${free[@]}" -- '- P1: US-1.AC1; files: a/' '- P2: US-1.AC2; files: ab/foo.py, a'

g=$d/gate; repo "$g" feature/x; w=$g/docs/work/x; mkdir -p "$w" "$g/.venv"
index "$w/index.md" '| P1 | a | none | todo |'; spec "$w/spec.md"
echo x > "$g/.venv/x"; echo '.venv/' > "$g/.gitignore"; echo 'node_modules/' > "$g/.worktreeinclude"; save "$g"
gate() { local name=$1 want=$2; shift 2; expect "gate: $name" $(( ${#want} > 0 )) "$want" wf gate "$@"; }
todo="$w/index.md:1: not every part is done. Fix: run /direct docs/work/x/spec.md to build the parts still to do, then /final-review docs/work/x/spec.md."
gate "clean" "" "$w/index.md"
gate "--final with a part to do" "$todo" "$w/spec.md" --final
gate "--direct with .venv not listed" "$g/.worktreeinclude: add .venv/ (ignored, so new worktrees lack it). Fix: add the line .venv/ to .worktreeinclude, commit, re-run." "$w/spec.md" --direct
echo '.venv' >> "$g/.worktreeinclude"
gate "uncommitted change" "$g: uncommitted changes (git status --porcelain is not empty)" "$w/spec.md"
index "$w/index.md" '| P1 | a | none | done abc |'; save "$g"
gate "--final with every part done" "" "$w/spec.md" --final
gate "--direct approved, .venv listed" "" "$w/spec.md" --direct
git -C "$g" checkout -qb other
gate "wrong branch" "$w/index.md:4: on branch other, want feature/x" "$w/index.md"
git -C "$g" checkout -q feature/x
expect "gate: bad mode" 2 "usage: wf gate <spec|index.md> [--final|--direct]" wf gate "$w/spec.md" --nope

git -C "$g" checkout -qb main; save "$g" "main moves on"
git -C "$g" update-ref refs/remotes/origin/main main; git -C "$g" checkout -q feature/x
fix_row() { index "$w/index.md" '| P1 | a | none | done abc |' "| F01 | fix | none | $1 |"; save "$g"; }
verdict() { printf 'Verdict: %s\nRange: origin/main...%s\n' "$1" "$(git -C "$g" rev-parse HEAD)" > "$w/review.md"; save "$g"; }
lacks='HEAD lacks origin/main. Fix: run git merge origin/main, then re-run.'
gate "no fix part, base not merged" "" "$w/spec.md" --direct
fix_row todo;       gate "todo fix part, base not merged" "$w/index.md:11: F01 is todo and $lacks" "$w/spec.md" --direct
fix_row 'done abc'; gate "done fix part, base not merged" "" "$w/spec.md" --direct
verdict FAIL;       gate "index.md wins over a FAIL review.md" "" "$w/spec.md" --direct
rm "$w/index.md";   save "$g"
gate "solo FAIL review, base not merged" "$w/review.md:1: Verdict is FAIL and $lacks" "$w/spec.md" --direct
gate "--final with no index" "" "$w/spec.md" --final
verdict PASS;       gate "solo PASS review, base not merged" "" "$w/spec.md" --direct
git -C "$g" update-ref -d refs/remotes/origin/main
verdict FAIL;       gate "solo FAIL review, base unknown" "" "$w/spec.md" --direct
fix_row todo;       gate "todo fix part, base unknown" "" "$w/spec.md" --direct
git -C "$g" update-ref refs/remotes/origin/main main; git -C "$g" merge -q --no-edit origin/main
rm "$w/index.md";   save "$g"
gate "solo FAIL review, base merged" "" "$w/spec.md" --direct
sedi 's/^Status: approved/Status: draft/' "$w/spec.md"; save "$g"
gate "--direct on a draft" "$w/spec.md:3: Status is draft, /direct needs approved. Fix: answer every OPEN: line, set Status: approved, commit, re-run." "$w/spec.md" --direct

v=$d/rev; repo "$v"; S=docs/work/x/spec.md; R=$v/docs/work/x/review.md; mkdir -p "$v/docs/work/x"
spec "$v/$S"; save "$v"; end=$(git -C "$v" rev-parse HEAD)
review() { # review [<sed script>]: a clean PASS at $end, edited
  printf '# X: final review\n\nVerdict: PASS\nSpec: %s\nRange: main...%s\nMode: full\nDate: 2026-11-21\n\n## Missing proof\n\nnone\n\n## Full suite\n\n`true`: pass\n\n## Verify\n\nnot run: no verify skill\n\n## Fix lines\n\nnone\n\n## OPEN\n\nnone.\n' "$S" "$end" > "$R"
  [ -z "${1:-}" ] || sedi "$1" "$R"
}
check_review() { # check_review <name> <sed script> [<output, @ is review.md>]
  review "$2"
  expect "check-review: $1" $(( $# > 2 )) "$(sed "s|@|$R|" <<<"${3:-}")" wf check-review "$R"
}
in_section() { echo "/^## $1/{n;n;s|.*|$2|;}"; }
no_run() { echo "@:19: Verify says the verify skill did not run (\"$1\"), but Verdict is PASS. Fix: put that line under OPEN and set Verdict: FAIL; only \"not run: no verify skill\" leaves a PASS standing."; }
missing='not run: verify skill missing: no SKILL.md'
check_review "clean PASS" ''
check_review "PASS with missing proof" "$(in_section 'Missing proof' 'US-2.AC1: no test')" '@:11: Missing proof is not none, but Verdict is PASS. Fix: set Verdict: FAIL and fix the missing proofs.'
check_review "older review with no Fix lines or OPEN" '/^## Fix lines/,$d'
check_review "PASS with fix lines" "$(in_section 'Fix lines' 'F01 a: fixes US-1.AC2')" '@:23: Fix lines is not none, but Verdict is PASS. Fix: set Verdict: FAIL.'
check_review "PASS with OPEN" "$(in_section OPEN 'Should x be y?')" '@:27: OPEN is not none, but Verdict is PASS. Fix: set Verdict: FAIL and escalate OPEN items to the user.'
check_review "overruled PASS may keep OPEN" "s/^Verdict: PASS/& (overruled by hand: J 2026-11-21)/;$(in_section OPEN 'Should x be y?')"
check_review "PASS with a Verify fail" "$(in_section Verify 'US-1.AC1: fail, got 3')" '@:19: Verify row says fail, but Verdict is PASS. Fix: set Verdict: FAIL and handle the failure or OPEN item.'
check_review "PASS with a Verify row not run" "$(in_section Verify 'US-1.AC1: not run, refused')" '@:19: Verify row says not run, but Verdict is PASS. Fix: set Verdict: FAIL and handle the failure or OPEN item.'
check_review "no verify skill, with a note" "$(in_section Verify 'not run: no verify skill (no SKILL.md). 0 minutes.')"
check_review "PASS with the verify skill missing" "$(in_section Verify "$missing")" "$(no_run "$missing")"
check_review "a longer word after the harmless text counts" "$(in_section Verify 'not run: no verify skillset')" "$(no_run 'not run: no verify skillset')"
check_review "FAIL with the verify skill missing under OPEN" "s/^Verdict: PASS/Verdict: FAIL/;$(in_section Verify "$missing");$(in_section OPEN "$missing")"
check_review "FAIL with nothing to do" 's/^Verdict: PASS/Verdict: FAIL/' '@:3: Verdict is FAIL, but Fix lines and OPEN are both none. Fix: list the fix items or OPEN questions.'
check_review "FAIL with a fix line" "s/^Verdict: PASS/Verdict: FAIL/;$(in_section 'Fix lines' 'F01 a: fixes US-1.AC2')"
check_review "diff-only PASS" 's/^Spec: .*/Spec: none/'
check_review "missing Spec line" '/^Spec:/d' "@:1: Spec: (none) cannot be read from $v. Fix: set Spec: to the spec path from the repo root, or \"none\" for a diff-only review."
check_review "Range end HEAD" 's/^Range: .*/Range: main...HEAD/' '@:5: Range end HEAD is not a commit sha. Fix: write Range: <BASE>...<HEAD sha> with the sha the review ran at.'

change() { # change <path>: the only file committed since the review
  end=$(git -C "$v" rev-parse HEAD); review; mkdir -p "$(dirname "$v/$1")"; echo "$end" > "$v/$1"; save "$v"
}
for p in docs/guide.md skills/x/docs/notes.md README.md TODOS.md DECISIONS.md CHANGELOG.md skills/x/README.md; do
  change "$p"; expect "check-review: $p changed since" 0 "" wf check-review "$R"
done
stale() { echo "$R:5: $1 changed since the Range end ${end:0:9}. Fix: re-run $2 (a delta run covers only these)."; }
for p in skills/x/SKILL.md skills/x/references/helper.md CLAUDE.md .claude/rules/style.md skills/x/MYREADME.md src/a.py; do
  change "$p"; expect "check-review: $p changed since" 1 "$(stale "$p" "/final-review $S")" wf check-review "$R"
done
expect "check-review: explicit head" 0 "" wf check-review "$R" HEAD~1
review 's/^Spec: .*/Spec: none/'
expect "check-review: diff-only stale" 1 "$(stale src/a.py /final-review)" wf check-review "$R"
end=$(git -C "$v" rev-parse HEAD); git -C "$v" checkout -q -f -b rebased HEAD~1; save "$v" rebased; review
expect "check-review: rebased branch" 1 "$R:5: Range end ${end:0:9} is not an ancestor of HEAD. Fix: re-run /final-review $S at this branch." wf check-review "$R"

b=$d/base; repo "$b"; save "$b"; git -C "$b" update-ref refs/remotes/origin/main HEAD
expect "base: nothing set" 2 "wf base: no base branch: constack.base is unset and origin/HEAD is missing. Fix: git config constack.base <branch>, or git remote set-head origin --auto" in_dir "$b" base
git -C "$b" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
expect "base: origin/HEAD" 0 $'origin/main\nwf base: from origin/HEAD (git config constack.base <branch> overrides it)' in_dir "$b" base
for name in staging origin/staging; do
  git -C "$b" config constack.base $name
  expect "base: constack.base $name" 0 $'origin/staging\nwf base: from git config constack.base' in_dir "$b" base
done
expect "base: extra argument" 2 "usage: wf base" wf base x

vskill() { expect "verify-skill: $1" "$3" "$4" in_dir "$2" verify-skill; }
skill() { mkdir -p "$1"; echo s > "$1/SKILL.md"; }
r=$d/own; repo "$r"; k=$r/.claude/skills; mkdir -p "$r/src" "$k/verify"; echo x > "$k/verify/tools.txt"
vskill "untracked verify files do not count" "$r" 0 none
save "$r"
unset_="not run: verify skill missing: the repo keeps files under .claude/skills/verify/ but has no .claude/skills/verify/SKILL.md, and git config constack.verify is unset. Fix: set git config constack.verify <path to the skill's SKILL.md>, which the overlay's installer does."
vskill "tracked verify files, config unset" "$r" 1 "$unset_"
vskill "tracked verify files, config unset, from a subfolder" "$r/src" 1 "$unset_"
git -C "$r" config constack.verify ""
vskill "an empty config counts as unset" "$r" 1 "$unset_"
skill "$d/overlay"; git -C "$r" config constack.verify "$d/overlay/SKILL.md"
vskill "config names a skill" "$r" 0 "$d/overlay/SKILL.md"
git -C "$r" config constack.verify "$d/gone/SKILL.md"
vskill "config names a missing file" "$r" 1 "not run: verify skill missing: git config constack.verify names $d/gone/SKILL.md, which does not exist. Fix: install or sync the overlay that provides the verify skill, or correct git config constack.verify."
skill "$k/verify-app"; mkdir -p "$k/verify-empty"
vskill "one generated skill wins over the config" "$r" 0 "$k/verify-app/SKILL.md"
vskill "one generated skill, from a subfolder" "$r/src" 0 "$k/verify-app/SKILL.md"
skill "$k/verify-other"
vskill "two generated skills" "$r" 1 "not run: verify skill missing: found 2 verify skills (.claude/skills/verify-app, .claude/skills/verify-other), and only one can be followed. Fix: merge them into one .claude/skills/verify-*/ folder, or add .claude/skills/verify/SKILL.md to say which to follow."
skill "$k/verify"
vskill "the repo's own skill wins over all" "$r" 0 "$k/verify/SKILL.md"
vskill "the repo's own skill, from a subfolder" "$r/src" 0 "$k/verify/SKILL.md"
vskill "outside a git repo" "$d" 2 "wf verify-skill: not in a git repo. Fix: run it from inside the repo under review."
expect "verify-skill: extra argument" 2 "usage: wf verify-skill" wf verify-skill x

exit $fail
