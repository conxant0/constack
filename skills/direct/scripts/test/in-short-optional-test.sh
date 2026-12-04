#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL in-short-optional-test: $*"; fail=1; }
wf=$(cd "$(dirname "$0")/.." && pwd)/wf

R=$d/r
mkdir -p "$R/docs/work/f"
git -C "$R" init -q
git -C "$R" config user.email t@t; git -C "$R" config user.name t
printf -- '- US-1.AC1: Given a, when b, then c\n- US-1.AC2: Given d, when e, then f\n' > "$R/docs/work/f/spec.md"
git -C "$R" add -A; git -C "$R" commit -q -m init
head=$(git -C "$R" rev-parse HEAD)
F=$R/docs/work/f/review.md

{ echo '# F: final review'; echo
  echo 'Verdict: PASS'; echo 'Spec: docs/work/f/spec.md'; echo "Range: $head...$head"; echo 'Mode: full'; echo 'Date: 2026-12-04'
  echo; echo '## Acceptance criteria'; echo; echo '| AC | Red commit | Test checks the AC | Note |'; echo '|---|---|---|---|'
  echo '| US-1.AC1 | abc12345 | yes | `bash t.sh` failed with the AC false, tried twice across every case the criterion names in the spec |'
  echo '| US-1.AC2 | def67890 | yes | |'
  echo; echo '## Full suite'; echo; echo '`test/run-all.sh`: pass'
  echo; echo '## Out of Scope'; echo; echo 'none'
  echo; echo '## Structure'; echo; echo '`wf size`: none'; echo 'none'
  echo; echo '## Security'; echo; echo 'none'; echo; echo 'Safe because: no input reaches a shell. Proof: `bash p.sh` -> ok'
  echo; echo '## Behaviour'; echo; echo 'none'; echo; echo '### Notes'; echo; echo 'none'
  echo; echo '## Verify'; echo; echo 'not run: no verify skill'
  echo; echo '## Check warnings'; echo; echo 'none'
  echo; echo '## Fix lines'; echo; echo 'none'
  echo; echo '## OPEN'; echo; echo 'none'
} > "$F"

out=$("$wf" check-review "$F" 2>&1); rc=$?
[ $rc = 0 ] && [ -z "$out" ] || bad "US-1.AC2 review with no In short section: exit $rc, want 0 with no output: $out"

[ $fail = 1 ] || echo "OK in-short-optional-test"
exit $fail
