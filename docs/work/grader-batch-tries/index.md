# Grader runs its break tries in one call: build index

Spec: docs/work/grader-batch-tries/spec.md
Branch: feature/grader-batch-tries
Base: origin/main
Test command: test/run-all.sh ~/.local/share/constack/venv/bin/python3

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | grader-batch-tries | none | done 333dca15 |
| P2 | grader brief uses try-breaks | P1 | done 55071c4f |
| F01 | try-breaks: exit 0 with a FAIL line is missed | none | done ce19abbd |
| F02 | try-breaks: missed then caught exits 1 | F01 | done 04841627 |
| F03 | try-breaks: uncommitted change reported before does-not-apply | F02 | done e75c6c90 |
| F04 | try-breaks: runner load failures are crashed, not caught | F03 | done 0ff488b0 |
| F05 | try-breaks: a test command that rewrites a patched file is refused | F04 | done 8b89c39c |
| F06 | try-breaks: empty test command gets the usage line | F05 | done 5c430988 |
| F07 | try-breaks: corrupt patch and outside-a-repo messages | F06 | done 0b837b57 |
| F08 | try-breaks: a lone FAILED ( summary of any kind is crashed | F07 | done 19af3099 |
| F09 | try-breaks: rewrite of another patch's file, and a new-file patch, are put back | F08 | done 203d9287 |

## Open questions

- Q1: US-1.AC5 lists five problems checked before the first patch is applied; when more than one is found (two missing patches, or a missing patch and a dirty file), does try-breaks print one FAIL line per problem or stop at the first? Answer: one FAIL line per patch with a problem, in the order given, for the first of: missing, empty, touched file dirty, does not apply; the no-patch command runs only when no patch has a problem; exit 2; check-mutation unchanged; US-1.AC5 reworded (fable)
- Q2: US-1.AC2 prints `crashed <patch>: <the last output line>`; what does it print when the test command exits non-zero with no output at all? Answer: `crashed <patch>: (no output)` only when the output is fully empty; the same rule for a command FAIL line quoting the last output line; US-1.AC2 reworded (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4, US-1.AC5, US-1.AC6; files: skills/direct/scripts/try-breaks, skills/direct/scripts/check-mutation, skills/direct/scripts/patch-lib.sh, skills/direct/scripts/test/try-breaks-test.sh
- P2: none (wording); files: skills/final-review/references/grader.md
- F01: US-1.AC1; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-test.sh; fixes: review.md Acceptance criteria US-1.AC1
- F02: US-1.AC3; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-test.sh; fixes: review.md Acceptance criteria US-1.AC3
- F03: US-1.AC5; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-test.sh; fixes: review.md Acceptance criteria US-1.AC5
- F04: US-1.AC7; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-test.sh; fixes: review.md Behaviour try-breaks:28
- F05: US-1.AC8; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-test.sh, skills/direct/scripts/patch-lib.sh; fixes: review.md Behaviour try-breaks:25
- F06: US-1.AC6; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-test.sh; fixes: review.md Behaviour try-breaks:3
- F07: US-1.AC9; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-test.sh; fixes: review.md Behaviour try-breaks:14
- F08: US-1.AC7; files: skills/direct/scripts/try-breaks, skills/direct/scripts/test/try-breaks-load-fail-test.sh; fixes: review.md Acceptance criteria US-1.AC7
- F09: US-1.AC8; files: skills/direct/scripts/try-breaks, skills/direct/scripts/patch-lib.sh, skills/direct/scripts/test/try-breaks-rewrite-test.sh; fixes: review.md Acceptance criteria US-1.AC8 and Behaviour try-breaks:11

## Rulings
- 2026-12-08, Q1 (fable): several AC5 problems at once; reproduced: check-mutation stops at the first missing patch, and an empty patch reads as dirty if the dirty check runs first; decided: one FAIL line per bad patch (missing, empty, dirty, does not apply, first that holds), no-patch command only when no patch line; why: the smaller change, every patch is checked anyway and it saves grader turns
- 2026-12-08, Q2 (fable): crash with no output; reproduced: tail of empty output prints 'crashed p.diff: ' with nothing after; decided: 'crashed <patch>: (no output)' only for fully empty output; why: the smaller change that keeps the line readable
- 2026-12-08, P1 (afk): first full run failed wf-test.sh 'check-review: stale PASS' once; it passed 5 reruns here and on origin/main, and the second full run passed; this branch does not touch wf or wf-test.sh, so it is an intermittent failure outside this change
- 2026-12-08, final-review (fable): vitest/unittest load failure reported caught (try-breaks:28); decided: reword US-1.AC1 and add US-1.AC7 (vitest FAIL <file> [ <file> ] and lines starting FAILED ( never count); why: existing behaviour stays, only the two lines that break 'a crash is not a catch' change
- 2026-12-08, final-review (fable): test command rewrites a patched file, missed and dirty tree (try-breaks:25); decided: add US-1.AC8, one command FAIL line, files put back, exit 2; why: existing behaviour stays, keeps US-1.AC4 true and reuses AC5's command FAIL format
- 2026-12-08, final-review (fable): empty test command gives missed (try-breaks:3); decided: reword US-1.AC6 Given to include empty or only-whitespace command; why: the smaller change, the usage line already says what to pass
- 2026-12-08, final-review (fable): corrupt patch says empty, outside a repo says does not apply (try-breaks:14, :5); decided: add US-1.AC9 with a 'not a valid diff' line and a 'not in a git repo' line; why: existing behaviour stays, the empty line and its tests stay as they are
- 2026-12-08, F01 (final-review): skills/direct/scripts/test/try-breaks-test.sh may change: add a case where the command exits 0 and prints FAIL: x
- 2026-12-08, F02 (final-review): skills/direct/scripts/test/try-breaks-test.sh may change: add a missed-then-caught exit-code case
- 2026-12-08, F03 (final-review): skills/direct/scripts/test/try-breaks-test.sh may change: dirty-file fixture whose edit also stops the patch applying
- 2026-12-08, F06 (final-review): skills/direct/scripts/test/try-breaks-test.sh may change: add empty and whitespace-only command cases to the AC6 checks
- 2026-12-08, lead (afk): wf lead flags the AC commits of P1 (7465bbd..bcde86b), built solo before this fix round turned orchestrated (7 AC ids); none is a commit of this run, so the lead check cannot print nothing on this branch; this run's own commits are only index and merge commits
- 2026-12-08, F03 (afk): first full run after merge e75c6c9 failed check-red-green-turn-test.sh 'US-2.AC2 ... started at 1796737073, before the other run ended at 1796737074' (a 1-second timing race while another repo run went in resolve-afk); it passed 3 reruns alone and the second full run passed; F03 changed only try-breaks-test.sh and its breaker result, so the failure is outside this change
- 2026-12-08, F04 (afk): first check-red-green run at 904fd68 failed check-red-green-turn-test.sh 'US-2.AC2 ... first full run started at 1796...' while another repo run went in resolve-afk (the same timing race logged for F03); it passed 3 reruns alone; F04 changed only try-breaks and a new try-breaks test file, so the failure is outside this change
- 2026-12-08, F05 (afk): first check-red-green run at 8c78d7c failed check-red-green-turn-test.sh 'US-2.AC2 ... the suite script's run (1796739069 to ...' (the same timing race as F03 and F04); it passed 3 reruns alone; F05 changed only try-breaks and a new try-breaks test file, so the failure is outside this change
- 2026-12-08, final-review (fable): new-file patch plus a rewriting test command leaves the tree dirty (try-breaks:11); reproduced: p4.sh after: [ M a.py], p4b.sh control after: []; decided: reword US-1.AC8's Given to name the new-file case, one fix line (F09) with the AC8 test gap; why: the smaller change, AC8's Then already promises an unchanged git status
- 2026-12-08, final-review (fable): patched path with a space skips the uncommitted-changes check (patch-lib.sh:6); reproduced: p5b.sh missed exit 1, origin/main check-mutation exit=0 with no dirty line; decided: Out of Scope line plus a TODOS.md entry; why: the smaller change, older than this branch and 0 of 26 grader patches hit it
- 2026-12-08, F08 (final-review): skills/direct/scripts/test/try-breaks-load-fail-test.sh may change: add a case whose only FAILED line is FAILED (failures=1) and one with FAILED (unexpected successes=1)
- 2026-12-08, F09 (final-review): skills/direct/scripts/test/try-breaks-rewrite-test.sh may change: add a case rewriting another patch's file while a different patch is applied, and new-file patch cases on the no-patch run and a patched run
- 2026-12-08, spec (afk): gate refused spec.md:50 (file paths in the Out of Scope line the final review added); reworded it without paths in 0a2afb7, no behaviour change
- 2026-12-08, F08 (afk): first check-red-green run at 39ded73 failed check-red-green-review-test.sh 'US-2.AC2 ... the check's full run ... started at 17967421' (the same timing race as F03 to F05, with another repo run going); it passed 3 reruns alone; F08 changed only try-breaks-load-fail-test.sh, so the failure is outside this change
- 2026-12-08, F08 (afk): second check-red-green run passed green at eea93b0 but its guard verify at 39ded73 failed check-red-green-turn-test.sh 'US-2.AC2 ... overlapped a full run' while other repo full runs went (seen in ps); it passed 3 reruns alone; outside this change

