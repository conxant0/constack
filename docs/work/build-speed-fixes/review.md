# Four fixes for a slow build day: final review

Verdict: PASS
Spec: docs/work/build-speed-fixes/spec.md
Range: origin/main...074da4b7ff5771a9a436e8424392b340ca845879
Mode: delta since 11beb1d79127e688d2f6c792ee5f4211f468d311
Date: 2026-12-04

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 257fd70 | yes | Tries: skills/direct/scripts/check-red-green.sh: pytest_cmd ignores the Test command's interpreter (`"${py:-python3}"` -> `"python3"`) -> check-red-green-frontend-red-test (the backend fails case: OK red line does not hold "test_new"); skills/direct/scripts/check-red-green.sh: the fb case drops the backend exit status (`cmd="($be); ($fc)"`) -> check-red-green-frontend-red-test (the backend fails case: exit 1, want 0); carried from 11beb1d |
| US-1.AC2 | c265f8b | yes | Tries: skills/direct/scripts/check-red-green.sh: the mutation run checks the patch with `git apply --check` instead of applying it -> check-red-green-frontend-guard-test (printed a guard-patch finding); skills/direct/scripts/check-red-green.sh: the Mutation patch check skipped when the run is narrowed -> check-red-green-frontend-guard-test (no WARN line with its Fix). The guard's Mutation patch (`f) cmd=${fc:-}` to `f) ;;`) changes production code only; carried from 11beb1d |
| US-1.AC3 | b777c22 | yes | Tries: skills/direct/scripts/check-red-green.sh: the fb case falls back to the frontend command when the other file is not a backend test -> check-red-green-frontend-fallback-test and check-red-green-frontend-snapshot-test (full Test command ran 1 times, want 2); skills/direct/scripts/check-red-green.sh: frontend_cmd accepts an empty step list -> check-red-green-frontend-fallback-test (no run test step: ran 1 times, want 2); carried from 11beb1d |
| US-1.AC4 | d3c4fc1 | yes | Tries: skills/direct/scripts/check-red-green.sh: narrowed() takes every frontend test file from `git ls-files` (mutations/US-1.AC4.diff, the guard's own Mutation patch) -> check-red-green-frontend-mixed-group-test (the runner got old.test.ts, want only the commit's frontend file); skills/direct/scripts/check-red-green.sh: frontend_cmd drops the commit's files after `bun run test` -> check-red-green-frontend-mixed-group-test (runner calls were [web:], want a.test.ts); also caught: `[^ =]` back to `[^ ]` in pytest_cmd -> check-red-green-frontend-mixed-group-test (the OK red line does not hold "test_new"). The guard's patch changes production code only, and the AC held before F02 (built in F01) |
| US-2.AC1 | c1ba39b | yes | Tries: skills/direct/scripts/review-lanes: whole body capped at 20 lines (`} \| head -20 \| sed`) -> review-lanes-tail-test; skills/direct/scripts/review-lanes: tail printed only when no failure line matched -> review-lanes-tail-test; carried from 11beb1d |
| US-2.AC2 | 97e85c1 | yes | Tries: skills/direct/scripts/review-lanes: FAIL dropped from the failure pattern -> review-lanes-frontend-fail-test; skills/direct/scripts/review-lanes: failure lines grepped from the last 20 lines only -> review-lanes-frontend-fail-test; carried from 11beb1d |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796390665 end=1796390721
LANE clean: PASS start=1796390665 end=1796390721 unset=2

## Out of Scope

none

`wf scope`: none. The delta since 11beb1d changes only skills/direct/scripts/test/check-red-green-frontend-mixed-group-test.sh and files under docs/; no Out of Scope line covers either.

Changes without a test: both wording lines happened (skills/final-review/SKILL.md:30, skills/direct/references/quality-reviewer.md:15); unchanged since b88b4fc.

## Structure

`wf size`: none
none

## Security

Carried from 11beb1d: no product code changed.
none

Coverage: the finder covered all 6 files of `git diff --name-only b88b4fc...HEAD` and the callers of pytest_cmd. Spot-checked caller: skills/direct/scripts/check-red-green.sh:91 (`be=$(pytest_cmd "" "$rest")`), joined at :96 and run via `run=$(narrowed "$r")` at :133 with `bash -o pipefail -c "$run"` at :136 and :162, as the report says.

Safe because: every file path from a commit that reaches the narrowed frontend command is escaped with `printf %q`, so a test file's name cannot run a shell command (the delta adds no new input: py and pre are still cut from the Test command, which the script already runs in full at :200). Proof, re-run at HEAD: `bash /tmp/fr-bsf-sec/proof.sh` -> 4 lines `safe [<name>]: runner got the literal name; OK   red US-1.AC1 ...`, exit=0.

## Behaviour

Carried from 11beb1d: no product code changed.
none

Re-check of the old note at check-red-green.sh:54-56: a backend-only red under the ai-agent-pr7b Test command shape now gives its own test's result (`bash /tmp/bsf-beh.t3XC/p1-backend-only-grouped.sh head` -> `OK   red US-1.AC1 d23dad6d: FAILED tests/test_new.py::test_new - assert 1 == 2`; passing red `FAIL red`, exit=1; guard `OK   guard ... Mutation: pkg/src.py: X = 3 -> test_new fails`). F01 fixed it; the note is dropped.

### Notes

- skills/direct/scripts/check-red-green.sh:54: a Test command whose `PY=` value is quoted (`PY="/x/python3"`, `PY='/x/python3'`) or an unquoted command substitution (`PY=$(git rev-parse --show-toplevel)/venv/bin/python3`) gets a cut interpreter word; a red whose test passes is `OK red` with `unexpected EOF` or `syntax error`, exit 0, and a healthy guard is `FAIL guard` (probe `bash /tmp/bsf-beh.t3XC/p6-ungrouped-and-guard.sh head|base`, cases a, f). Common: no (measured: 0 of 391 product index Test commands use `PY="/`, `PY='` or `PY=$(`). older, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:54: `PY=$PWD/venv/bin/python3` is copied unexpanded and evaluated after `cd <test root>`; a red whose test passes is `OK red` with `No such file or directory`, exit 0, and a healthy guard is `FAIL guard` (probe `bash /tmp/bsf-beh.t3XC/p6-ungrouped-and-guard.sh head|base`, case k; base gives the same verdicts with `-m: command not found`). Common: no (measured: 0 of 391 product index Test commands use `PY=$PWD` or `PY=$(pwd`). older, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:58: a Test command that runs `$PY -m pytest` with `PY` set only in the caller's environment (no `PY=` in the command) is narrowed with `python3`; a red whose test passes is `OK red` with `/usr/bin/python3: No module named pytest`, exit 0 (probe `bash /tmp/bsf-beh.t3XC/p4-env-py-and-empty.sh head|base`, case a; same reply on both). Common: yes (measured: 10 of 391 product index Test commands use `$PY` with no `PY=`, all in one feature). older, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:58: a Test command with bare `python -m pytest` is narrowed with `python3`; when that is a different interpreter, a red whose test passes is `OK red` with `No module named pytest`, exit 0 (probe `bash /tmp/bsf-beh.t3XC/p6-ungrouped-and-guard.sh head|base`, case n). Common: no (measured: 0 of 60 product index Test commands with bare `python -m` can reach it here: `command -v python` finds none on this machine). older, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:54: `/python3?` cuts `…/python3.12` to `…/python3`; when the `python3` beside it is another interpreter, a red whose test passes is `OK red` with `No module named pytest`, exit 0 (probe `bash /tmp/bsf-beh.t3XC/p6-ungrouped-and-guard.sh head|base`, cases l, m). Common: no (measured: 0 of 391 product index Test commands name `python3.N`). older, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:162: a red commit that adds a test file with no tests makes pytest exit 5, which counts as red: `OK   red ...: no tests ran in 0.00s`, exit 0 (probe `bash /tmp/bsf-beh.t3XC/p6-ungrouped-and-guard.sh head|base`, case o). Common: no (measured: 0 of 0 red commits seen with an empty test file; normal path: a red commit adds a failing test). older, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:72-75: a frontend step with a runner flag before `run test` (`bun --cwd packages/frontend run test`) takes the flag's argument as the runner; a red whose test passes is `OK red` with `command not found`, exit 0 (probe `bash /tmp/bsf-probe.JZya/probes/p4-runner-flags.sh head|base`, re-run at HEAD). Common: no (measured: 0 of 6 distinct product index Test commands with a `run test` step put a flag before it). neither, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:81: a Test command with `export PATH=$(pwd)/bin:$PATH` copies `export PATH=$(pwd` into the narrowed command, which cannot parse; a red whose test passes is `OK red`, exit 0 (probe `bash /tmp/bsf-probe.JZya/probes/p7-path-subst.sh head|base`, re-run at HEAD). Common: no (measured: 0 of 6 distinct product index Test commands with a `run test` step use `export PATH=$(`). neither, carried from 11beb1d
- skills/direct/scripts/check-red-green.sh:76-77: a frontend test in a package the Test command never runs is judged by its narrowed run (`OK red`) while the HEAD check never runs it (probe `bash /tmp/bsf-probe.JZya/probes/p5-test-outside-suite.sh head|base`, re-run at HEAD). Common: no (measured: 0 of 147 product red or guard commits that touch a frontend test touch one outside packages/frontend). neither, carried from 11beb1d
- skills/direct/scripts/review-lanes:104: a failed lane whose output has no trailing newline glues the next `LANE` header onto its last body line (probe `bash /tmp/bsf-probe.JZya/probes/p6-lanes-no-newline.sh head|base`). Common: no (measured: 0 of 0 kept lane logs; normal path: pytest and the frontend runner end their output with a newline). neither, carried from 11beb1d
- skills/final-review/SKILL.md:30: a test that fails only in the clean lane because it needs a removed env variable passes alone 3 of 3 times in the review's own tree, so the new exception writes it down as a load failure, which disagrees with the sentence before it (read, no run). Common: no (measured: 0 of 6 product review.md files with `LANE clean:` headers had a clean-only failure). neither, carried from 11beb1d

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## OPEN

none
