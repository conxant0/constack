#!/usr/bin/env bash
# wf reads fix lines (F<nn> parts) in a /direct index: parts, scope and gate --final.
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
plan() { # plan <name> <n ACs> <table rows>... -- <part lines>...
  local p=$d/$1 n=$2 i; shift 2; mkdir -p "$p"
  { printf '# X\n\nStatus: approved\n\n### US-1 x\n\n'; for ((i = 1; i <= n; i++)); do printf -- '- US-1.AC%d: Given a, when b, then c.\n' $i; done; } > "$p/spec.md"
  { printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: b\nBase: origin/main\nTest command: `true`\n\n'
    printf '| Part | Title | Blocked by | Status |\n|---|---|---|---|\n'
    while [ "$1" != -- ]; do printf '%s\n' "$1"; shift; done; shift
    printf '\n## Open questions\n\nnone\n\n## Parts\n\n'; printf '%s\n' "$@"; printf '\n## Rulings\n'; } > "$p/index.md"
}
expect() {
  local name=$1 want_rc=$2 want=$3 out rc; shift 3
  out=$("$wf" "$@" 2>&1); rc=$?
  if [ "$rc" != "$want_rc" ] || [ "$out" != "$want" ]; then
    printf 'FAIL %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$name" "$rc" "$out" "$want_rc" "$want"; fail=1
  fi
}

# US-1.AC4: an AC may sit on several lines when at most one of them is not done
plan redo 2 '| P1 | a | none | done abc12345 |' '| F01 | fix | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- F01: US-1.AC2; files: b.sh'
expect "US-1.AC4 done part then todo fix line" 0 "" parts "$d/redo/index.md"
plan redo2 2 '| P1 | a | none | done abc12345 |' '| F01 | fix | P1 | todo |' -- '- F01: US-1.AC2; files: b.sh' '- P1: US-1.AC1, US-1.AC2; files: a.sh'
expect "US-1.AC4 todo fix line then done part" 0 "" parts "$d/redo2/index.md"
plan open 2 '| P1 | a | none | todo |' '| F01 | fix | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- F01: US-1.AC2; files: b.sh'
expect "US-1.AC4 part still todo" 1 "$d/open/index.md:20: US-1.AC2 is listed under P1 and F01. Fix: leave it in one of them." parts "$d/open/index.md"
plan doing 2 '| P1 | a | none | doing |' '| F01 | fix | P1 | todo |' -- '- F01: US-1.AC2; files: b.sh' '- P1: US-1.AC1, US-1.AC2; files: a.sh'
expect "US-1.AC4 part still doing" 1 "$d/doing/index.md:20: US-1.AC2 is listed under F01 and P1. Fix: leave it in one of them." parts "$d/doing/index.md"
plan twofix 2 '| P1 | a | none | done abc12345 |' '| F01 | fix | P1 | todo |' '| F02 | fix | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: a.sh' '- F01: US-1.AC2; files: b.sh' '- F02: US-1.AC2; files: c.sh'
expect "US-1.AC4 two todo fix lines" 1 "$d/twofix/index.md:22: US-1.AC2 is listed under F01 and F02. Fix: leave it in one of them." parts "$d/twofix/index.md"

# US-1.AC5: a fix line with no AC ids names its kind, and its fixes: note is neither files nor ACs
plan rm 9 '| P1 | a | none | done abc12345 |' '| F02 | fix | P1 | todo |' '| P2 | b | none | todo |' -- "- P1: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4, US-1.AC5, US-1.AC6, US-1.AC7, US-1.AC8; files: x.sh" '- F02: none (removal); files: a.sh, b.sh; fixes: review.md Out of Scope line 3, US-1.AC9' '- P2: US-1.AC9; files: review.md'
expect "US-1.AC5 fixes note is not files or ACs" 0 "" parts "$d/rm/index.md"
plan rmclash 2 '| P1 | a | none | done abc12345 |' '| F02 | fix | P1 | todo |' '| P3 | c | P1 | todo |' -- '- P1: US-1.AC1, US-1.AC2; files: x.sh' '- F02: none (removal); files: a.sh, b.sh; fixes: review.md Out of Scope line 3, US-1.AC9' '- P3: none; files: b.sh'
expect "US-1.AC5 b.sh is F02's file" 1 "$d/rmclash/index.md:22: F02 and P3 both list b.sh, and neither is blocked by the other. Fix: give the file to one part, or order the two (one blocked by the other)." parts "$d/rmclash/index.md"
plan kinds 1 '| P1 | a | none | done abc12345 |' '| F04 | fix | P1 | todo |' '| F05 | fix | F04 | todo |' '| F06 | fix | F05 | todo |' -- '- P1: US-1.AC1; files: x.sh' '- F04: none (test isolation); files: c.sh' '- F05: none (refactor); files: c.sh' '- F06: none; files: c.sh'
expect "US-1.AC5 the three kinds and bare none" 0 "" parts "$d/kinds/index.md"
plan docs 1 '| P1 | a | none | done abc12345 |' '| F03 | fix | P1 | todo |' -- '- P1: US-1.AC1; files: x.sh' '- F03: none (docs); files: c.sh'
expect "US-1.AC5 unknown kind" 1 "$d/docs/index.md:20: F03 says none (docs), but a fix line with no AC ids needs one of the kinds removal, test isolation or refactor. Fix: write none (removal), none (test isolation) or none (refactor), or list the AC ids it re-delivers." parts "$d/docs/index.md"
case $("$wf" parts "$d/docs/index.md" 2>&1) in *"Fix: "*removal*"test isolation"*refactor*) ;; *) echo "FAIL US-1.AC5 the Fix: does not name removal, test isolation and refactor"; fail=1 ;; esac

# US-1.AC6: wf scope counts the files: of every part line, not its fixes: note; ticket files still count
r=$d/scope; mkdir -p "$r"; git -C "$r" init -q -b main; git -C "$r" config user.email t@t; git -C "$r" config user.name t
echo a > "$r/README"; git -C "$r" add -A; git -C "$r" commit -qm base
git -C "$r" checkout -qb feature/x; x=$r/docs/work/x; mkdir -p "$x" "$r/src" "$r/lib/deep"
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\nTest command: `true`\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | done abc12345 |\n| F01 | fix | P1 | todo |\n\n## Open questions\n\nnone\n\n## Parts\n\n- P1: US-1.AC1; files: src/a.py, lib/\n- F01: US-1.AC1; files: src/b.py; fixes: src/note.py line 3\n' > "$x/index.md"
for p in src/a.py lib/deep/m.py src/b.py src/note.py src/extra.py; do echo x > "$r/$p"; done
git -C "$r" add -A; git -C "$r" commit -qm work
fixln() { printf '%s: changed, but no part lists it after files: in %s. Fix: add it after files: on the line of the part that changes it, or revert the change.' "$1" "$x/index.md"; }
expect "US-1.AC6 parts index, no tickets folder" 1 "$(fixln src/extra.py)
$(fixln src/note.py)" scope "$x/index.md"
mkdir -p "$x/tickets"; printf '# T01 a\n\n## Files\n\n- modify: src/extra.py\n' > "$x/tickets/T01-a.md"; git -C "$r" add -A; git -C "$r" commit -qm 'docs(slice): T01'
expect "US-1.AC6 parts index with a tickets folder" 1 "$(fixln src/note.py)" scope "$x/index.md"

# US-3.AC2: with a todo F row, gate --final sends the owner to /direct, with or without a tickets folder
g=$d/gate; mkdir -p "$g"; git -C "$g" init -q -b main; git -C "$g" config user.email t@t; git -C "$g" config user.name t
echo a > "$g/app.txt"; git -C "$g" add -A; git -C "$g" commit -qm base
git -C "$g" checkout -qb feature/x; x=$g/docs/work/x; mkdir -p "$x"
printf '# X\n\nStatus: approved\nBranch: feature/x\nBase: main\n' > "$x/spec.md"
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\nTest command: `true`\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | done abc12345 |\n| P2 | b | P1 | done abc12345 |\n| F01 | fix | P2 | todo |\n\n## Open questions\n\nnone\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n- P2: US-1.AC2; files: b.sh\n- F01: US-1.AC2; files: b.sh; fixes: review.md US-1.AC2\n' > "$x/index.md"
git -C "$g" add -A; git -C "$g" commit -qm 'docs(final-review): F01'
todo="$x/index.md:1: not every part is done. Fix: run /direct docs/work/x/spec.md to build the parts still to do, then /final-review docs/work/x/spec.md."
gate_is() { # gate_is <name> <want>: gate --final exits 1 with exactly <want> and never names /build
  local out rc; out=$("$wf" gate "$x/spec.md" --final 2>&1); rc=$?
  [ "$rc" = 1 ] && [ "$out" = "$2" ] || { printf 'FAIL %s: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$1" "$rc" "$out" "$2"; fail=1; }
  case $out in *"/build"*) echo "FAIL $1: the reply names /build: $out"; fail=1 ;; esac
}
gate_is "US-3.AC2 todo F row, no tickets folder" "$todo"
mkdir -p "$x/tickets"; echo t > "$x/tickets/T01-a.md"; git -C "$g" add -A; git -C "$g" commit -qm 'docs(slice): T01'
gate_is "US-3.AC2 todo F row, tickets folder" "$todo"
sed -i.bak 's/^| F01 | fix | P2 | todo |$/| F01 | fix | P2 | doing |/' "$x/index.md"; rm -f "$x/index.md.bak"; git -C "$g" commit -qam 'docs(build): F01 doing'
git -C "$g" checkout -qb helper; echo b > "$g/b.sh"; git -C "$g" add -A; git -C "$g" commit -qm 'feat(US-1.AC2): green'
git -C "$g" checkout -q feature/x; git -C "$g" merge -q --no-ff helper -m 'merge F01: fix'
sha=$(git -C "$g" rev-parse --short=8 HEAD)
gate_is "US-3.AC2 merged F01 still doing, tickets folder" "$x/index.md:12: F01 is merged ($sha) but still doing. Fix: finish the no-ticket build (lead check, quality review, full suite), then run wf done $x/index.md F01 $sha."

# wf lane: the one rule afk-loop and gate --final share
plan ln1 1 '| P1 | a | none | todo |' -- '- P1: US-1.AC1; files: a.sh'
expect "lane: parts, no tickets folder" 0 direct lane "$d/ln1/index.md"
plan ln2 1 '| P1 | a | none | done abc12345 |' '| F01 | fix | P1 | todo |' -- '- P1: US-1.AC1; files: a.sh' '- F01: US-1.AC1; files: a.sh'
mkdir -p "$d/ln2/tickets"
expect "lane: parts, tickets folder, F row todo" 0 direct lane "$d/ln2/index.md"
sed -i.bak 's/^| F01 | fix | P1 | todo |$/| F01 | fix | P1 | doing |/' "$d/ln2/index.md"; rm -f "$d/ln2/index.md.bak"
expect "lane: parts, tickets folder, F row doing" 0 direct lane "$d/ln2/index.md"
sed -i.bak 's/^| F01 | fix | P1 | doing |$/| F01 | fix | P1 | done abc12345 |/' "$d/ln2/index.md"; rm -f "$d/ln2/index.md.bak"
expect "lane: parts, tickets folder, F row done" 0 build lane "$d/ln2/index.md"
plan ln3 1 '| T01 | a | none | todo |' -- '- T01: US-1.AC1; files: a.sh'
mkdir -p "$d/ln3/tickets"
expect "lane: parts, tickets folder, only T rows" 0 build lane "$d/ln3/index.md"
printf '# X\n\nBase: main\n\n| Ticket | Title | Blocked by | Status |\n|---|---|---|---|\n| F01 | a | none | todo |\n' > "$d/ln4.md"
expect "lane: no Parts" 0 build lane "$d/ln4.md"
expect "lane: unreadable index" 2 "$d/nope.md: cannot read" lane "$d/nope.md"

[ $fail = 0 ] && echo "OK fix-lines-wf-test"; exit $fail
