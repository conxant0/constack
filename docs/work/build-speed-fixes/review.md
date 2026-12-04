# Four fixes for a slow build day: final review

Verdict: FAIL
Spec: docs/work/build-speed-fixes/spec.md
Range: origin/main...b88b4fcc799fc711611c90696b48c0933f364c7a
Mode: full
Date: 2026-12-04

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 257fd70 | yes | Tries: skills/direct/scripts/check-red-green.sh: export PATH steps dropped from the narrowed frontend command -> check-red-green-frontend-red-test and check-red-green-frontend-ext-test; skills/direct/scripts/check-red-green.sh: mixed command changed to `($be) && ($fc)` so the frontend run is skipped when the backend fails -> check-red-green-frontend-red-test (runner calls were [web:]) |
| US-1.AC2 | c265f8b | yes | Tries: skills/direct/scripts/check-red-green.sh: guards never narrowed, `run=$verify` for kind guard -> check-red-green-frontend-guard-test (full Test command ran 3 times, want 1); skills/direct/scripts/check-red-green.sh: the run with the Mutation patch applied uses `$verify` instead of `$run` -> check-red-green-frontend-guard-test (ran 2 times, want 1). The guard's Mutation patch changes production code only (`f) cmd=${fc:-}` to `f) ;;`) |
| US-1.AC3 | b777c22 | yes | Tries: skills/direct/scripts/check-red-green.sh: the npm fallback line removed -> check-red-green-frontend-fallback-test (npm run test: full Test command ran 1 times, want 2); skills/direct/scripts/check-red-green.sh: package list cut with `head -n 1` -> check-red-green-frontend-fallback-test (two packages: ran 1 times, want 2) |
| US-2.AC1 | c1ba39b | yes | Tries: skills/direct/scripts/review-lanes: `tail -20` changed to `tail -19` -> review-lanes-tail-test; skills/direct/scripts/review-lanes: tail taken from the failure lines (`head -40 \| tail -20`) instead of the output -> review-lanes-tail-test and review-lanes-frontend-fail-test |
| US-2.AC2 | 97e85c1 | yes | Tries: skills/direct/scripts/review-lanes: optional leading space removed from the failure pattern -> review-lanes-frontend-fail-test; skills/direct/scripts/review-lanes: separator `[ :]` narrowed to `:` -> review-lanes-frontend-fail-test |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796386529 end=1796386586
LANE clean: PASS start=1796386529 end=1796386586 unset=2

## Out of Scope

none

`wf scope` listed two changed test files no part line names: skills/direct/scripts/test/check-red-green-frontend-ext-test.sh (4e1c14c, tests US-1.AC1) and skills/direct/scripts/test/check-red-green-frontend-snapshot-test.sh (e65d421, tests US-1.AC3). Both are tests added by the breaker fixes the index's Rulings record; no Out of Scope line excludes them. Added to P2's files: in the index.

Changes without a test: both wording lines happened (skills/final-review/SKILL.md:30, skills/direct/references/quality-reviewer.md:15).

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 16 files of `git diff --name-only origin/main...HEAD`. Spot-checked caller: skills/direct/scripts/check-red-green.sh:133 (`run=$(narrowed "$r")`), run with `bash -o pipefail -c "$run"` at :136, as the report says.

Safe because: every file path from a commit that reaches the narrowed frontend command is escaped with `printf %q`, so a test file's name cannot run a shell command. Proof: `bash /tmp/fr-bsf-sec/proof.sh` (commits test files named `a$(touch PWNED1).test.ts`, `a;touch PWNED2;.test.ts`, `` a`touch PWNED3`.test.ts `` and `a'$(touch PWNED4)'.test.ts`, runs the real check-red-green.sh, looks for PWNED files and reads the runner's log) -> 4 lines `safe [<name>]: runner got the literal name; OK   red US-1.AC1 ...`, exit=0.

## Behaviour

- skills/direct/scripts/check-red-green.sh:96: a red or guard commit that touches a frontend test and a backend test, under a Test command shaped like ai-agent-pr7b's (`PY=<python> && export PATH=... && cd packages/backend && { $PY -m pytest ...; } && ... bun run test`). `pytest_cmd` (:54-56) builds `cd packages/backend/ && { PY=<python> -m pytest ...` with an unclosed `{`, and :96 wraps it in `( )`, so the whole narrowed command is a syntax error. The user gets: a red whose tests already pass is `OK   red ...: bash: -c: line 1: syntax error near unexpected token ')'` with exit 0 (should be `FAIL red`); a red that really fails is `OK red` with the syntax error, not its own failure; a healthy guard is `FAIL guard ...: verify failed at the guard commit` with a Fix telling the builder to turn it into a red. Money: no. Common: yes (measured: 16 of 66 red or guard commits that touch a frontend test on feature/ai-agent-pr7b, whose index has this Test command shape, also touch a backend test). Probe: `bash /tmp/bsf-probe.JZya/probes/p1-real-cmd-mixed.sh head` -> `OK   red US-1.AC1 9ea518c7: bash: -c: line 1: syntax error near unexpected token ')'` / `exit=0`; with `base` -> `FAIL red US-1.AC1 ...: verify passed at the red commit` / `exit=1`. `bash /tmp/bsf-probe.JZya/probes/p3-real-cmd-mixed-guard.sh head` -> `FAIL guard US-1.AC2 91712351: verify failed at the guard commit: bash: -c: line 1: syntax error ...` / `exit=1`; with `base` -> `OK   guard US-1.AC2 ...` / `exit=0`. Base gives a different reply (it runs the full Test command for these commits). Decided (fable): new US-1.AC4 pins the printed verdicts and one full run for HEAD only, so the fix must narrow, not fall back (F01).

### Notes

The probes' `head` argument runs a frozen copy of b88b4fc under /tmp/bsf-probe.JZya/head: refresh it from the new HEAD (`git archive HEAD skills | tar -x -C /tmp/bsf-probe.JZya/head`) before re-running a probe after F01.

- skills/direct/scripts/check-red-green.sh:54-56 (F01 may repair this as a side effect; nothing forbids it): a backend-only red commit under the ai-agent-pr7b Test command shape gets `OK   red ...: bash: -c: line 2: syntax error: unexpected end of file` instead of its own test's result (probe `bash /tmp/bsf-probe.JZya/probes/p8-real-cmd-controls.sh head|base`, case C, same on both). Common: yes (measured: 89 of 155 red or guard commits on feature/ai-agent-pr7b are backend-only). older
- skills/direct/scripts/check-red-green.sh:72-75: a frontend step with a runner flag before `run test` (`bun --cwd packages/frontend run test`, `npm --prefix packages/frontend run test`) takes the flag's argument as the runner; a red whose test passes is `OK red` with `command not found`, exit 0 (probe `bash /tmp/bsf-probe.JZya/probes/p4-runner-flags.sh head|base`). Common: no (measured: 0 of 5 product index Test commands with a `run test` step put a flag before it). neither
- skills/direct/scripts/check-red-green.sh:81: a Test command with `export PATH=$(pwd)/bin:$PATH` copies `export PATH=$(pwd` into the narrowed command, which cannot parse; a red whose test passes is `OK red`, exit 0 (probe `bash /tmp/bsf-probe.JZya/probes/p7-path-subst.sh head|base`). Common: no (measured: 0 of 5 product index Test commands with a `run test` step use `export PATH=$(`). neither
- skills/direct/scripts/check-red-green.sh:76-77: a frontend test in a package the Test command never runs is judged by its narrowed run (`OK red`) while the HEAD check never runs it, so it can still fail at HEAD (probe `bash /tmp/bsf-probe.JZya/probes/p5-test-outside-suite.sh head|base`; the backend case already behaves this way at Base, p9). Common: no (measured: 0 of 147 product red or guard commits that touch a frontend test touch one outside packages/frontend). neither
- skills/direct/scripts/review-lanes:104: a failed lane whose output has no trailing newline glues the next `LANE` header onto its last body line (probe `bash /tmp/bsf-probe.JZya/probes/p6-lanes-no-newline.sh head|base`: 1 line starting `LANE ` on head, 2 on base). Common: no (measured: 0 of 0 kept lane logs; normal path: pytest and the frontend runner end their output with a newline). neither
- skills/final-review/SKILL.md:30: a test that fails only in the clean lane because it needs a removed env variable passes alone 3 of 3 times in the review's own tree, so the new exception writes it down as a load failure, which disagrees with the sentence before it (read, no run). Common: no (measured: 0 of 6 product review.md files with `LANE clean:` headers had a clean-only failure). neither

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

F01 mixed frontend and backend commit under a grouped PY= Test command: fixes US-1.AC4 (Behaviour, check-red-green.sh:96)

## OPEN

none
