#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-fixture.sh"
export HOME=$d TMPDIR=$d/tmp MARK=$d/ran; mkdir -p "$TMPDIR"

fixture() { # fixture <name>: a repo in $r whose test command marks each run and fails while $d/fail exists
  r=$d/$1; log=$r/.git/suite-runs.tsv; repo "$r"; mkdir -p "$r/docs/work/f"; cd "$r" || exit 1
  echo 'echo ran >> "$MARK"; [ ! -f "'"$d"'/fail" ]' > run.sh; echo v1 > app.sh
  echo 'Test command: `bash run.sh`' > docs/work/f/index.md; save .
}
lanes() { rm -f "$MARK"; out=$("$s/review-lanes" "$@" HEAD 2>&1); rc=$?; }
reused() { # reused <name> [<command>]
  lanes --reuse --cmd "${2:-bash run.sh}"
  [ $rc = 0 ] && [[ $out == "LANE clean: PASS reused=${sha:0:8} at="* ]] && [ ! -e "$MARK" ] || bad "$1: did not reuse the passing run (exit $rc): $out"
}
fresh() { # fresh <name> [<command>]
  lanes --reuse --cmd "${2:-bash run.sh}"
  [ -e "$MARK" ] && [[ $out != *reused=* ]] || bad "$1: reused an earlier pass (exit $rc): $out"
}
fails() { touch "$d/fail"; lanes --cmd "bash run.sh"; rm "$d/fail"; }
row() { printf '2026-01-01T00:00:00Z\t2026-01-01T00:00:01Z\t0\tclean-checkout\t%s\tdirty: no\t0\t%s\tbash run.sh' "$1" "$r"; }

fixture main; sha=$(git rev-parse HEAD)
fresh "no run yet"
reused "same commit"
same "a reused run leaves no record" "$(wc -l < "$log" | tr -d ' ')" 1
cd "$d" || exit 1
lanes --reuse "$r/docs/work/f/index.md"; [[ $out == *reused=* ]] || bad "command from the index, started outside the repo: $out"
lanes "$r/docs/work/f/index.md"; [ -e "$MARK" ] || bad "without --reuse the suite did not run: $out"
cd "$r" || exit 1
same "a run started outside the repo is recorded in it" "$(wc -l < "$log" | tr -d ' ')" 2
echo note > docs/work/f/notes–1.md; save .
reused "only docs/work changed since, in a file with a non-ASCII name"
fresh "another command" "bash run.sh && true"
fails; fresh "newer failure on a commit with only docs/work changes"
echo v2 > app.sh; save .; fresh "code changed since"
echo dirty >> app.sh; fresh "uncommitted change"; git checkout -q app.sh
fails; fresh "newer failure on the same commit"
git mv app.sh docs/work/f/app.sh; save .; fresh "code moved into docs/work"

fixture forged
lanes --cmd $'bash run.sh\t--smoke'; fresh "a command that only starts with this one"
rm "$log"; lanes --cmd "true"$'\n'"$(row "$(git rev-parse HEAD)")"; fresh "a record written through a newline in the command"
row HEAD > "$log"; fresh "a record that names HEAD instead of a commit"

fixture origin; sha=$(git rev-parse HEAD); echo v2 > app.sh; save .
git config uploadpack.allowFilter true
git clone -q --filter=tree:0 "file://$r" "$d/partial" 2> /dev/null; rm -rf "$r"
r=$d/partial; cd "$r" || exit 1; row "$sha" > .git/suite-runs.tsv
fresh "git cannot compare the two commits"

fixture submodule; repo "$d/sub"; echo v1 > "$d/sub/lib"; save "$d/sub"
git -c protocol.file.allow=always submodule add -q "$d/sub" sub; git config -f .gitmodules submodule.sub.ignore all; save .
lanes --cmd "bash run.sh"
save sub bump; git add sub; git commit -qm bump
fresh "a submodule moved, with ignore = all"

fixture include; mkdir cache; touch cache/marker; echo cache/ > .gitignore; : > .worktreeinclude; save .
echo cache/ > .worktreeinclude; lanes --cmd "[ -f cache/marker ]"; git checkout -q .worktreeinclude
lanes --reuse --cmd "[ -f cache/marker ]"
[ $rc = 1 ] && [[ $out != *reused=* ]] || bad "a run with an uncommitted .worktreeinclude counted as clean (exit $rc): $out"

exit $fail
