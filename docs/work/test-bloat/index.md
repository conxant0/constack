# Stop writing tests for removals and wording: build index

Spec: docs/work/test-bloat/spec.md
Branch: feature/test-bloat
Base: origin/main
Test command: test/run-all.sh ~/.local/share/constack/venv/bin/python3

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | remove the wording check and banned tests | none | done 6b1798c7 |
| P2 | spec and parts checks | P1 | done 0c044d2c |
| P3 | rules and docs | P2 | done 9763ac95 |
| P4 | /direct's index step gives the no-test lines parts | P3 | done bf21326e |
| F01 | US-1.AC1 test: the When alone decides | none | done 8484da32 |
| F02 | US-1.AC4 test: model rule before wording rule | F01 | done 080efd44 |

## Open questions

- Q1: The spec's "Changes without a test" lines are delivered by `none (removal)` / `none (wording)` parts (spec Decisions), but /direct solo writes one row holding every AC. What parts does the index hold, in what order? Answer: three chained parts: P1 none (removal), one `chore(removal):` commit for all removal lines; P2 the six ACs, blocked by P1; P3 none (wording), one `docs(wording):` commit, blocked by P2; still solo, built line by line (fable)
- Q2: US-1.AC2 never names the phrase that flags its first example (`then the quick skill no longer exists and no instruction refers to it`). Which phrases after `then` trigger the removal line? Answer: the text after `then` holds `no longer exist`, `stays deleted`, `stays removed`, `stays gone` or `a test fails if`; US-1.AC2 reworded to name them (fable)
- Q3: Where do the When and the Then text start and end for US-1.AC1 and US-1.AC2 when a line has no `, then`, or more than one `when` / `then`? Answer: When is the text after the first whole word `when` up to the first `, then` after it (else up to the first whole word `then`), trimmed of spaces, commas and a final full stop; Then is everything after that `then`; a line with no when or then after it is not read by either rule; both read the backtick-stripped, lowercased text (fable)
- Q4: US-2.AC1 flags a bare `none`; existing fixtures pin bare `none` as printing nothing (parts-test rows P3, fix-lines-wf-test kinds F06 and rmclash P3) and the old fix-line message (fix-lines-wf-test docs). What changes in those tests, and what does a bare `none` print as what it wrote? Answer: bare `none` prints `<id> says none, but ...`; the rule reads a line holding no AC id that starts with `none`; parts-test rows P3 and fix-lines-wf-test rmclash P3 become `none (refactor)`, kinds F06 becomes `none (wording)` still printing nothing, the docs test expects the new message, all in the US-2.AC1 red commit; the new test carries its own bare `none` case (fable)
- Q5: /direct Step 5 (Copy check) runs mutate-copy, which the spec removes and which reads only Python files; this branch changes no Python. Does this session run it? Answer: no; the repo has no Python and P1 removes the step (fable)

## Parts

- P1: none (removal); files: skills/, test/, install.sh, README.md, TODOS.md
- P2: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4, US-2.AC1, US-2.AC2; files: skills/build/scripts/wf, skills/build/scripts/test/, skills/build/scripts/check-red-green.sh
- P3: none (wording); files: skills/, CLAUDE.md, DECISIONS.md, README.md
- P4: none (wording); files: skills/direct/SKILL.md
- F01: US-1.AC1; files: skills/build/scripts/test/model-acs-test.sh; fixes: review.md Acceptance criteria US-1.AC1
- F02: US-1.AC4; files: skills/build/scripts/test/model-acs-test.sh; fixes: review.md Acceptance criteria US-1.AC4

## Rulings
- 2026-12-01, Q1 (fable): parts for the no-test lines; reproduced: P1 removal / P2 ACs / P3 wording passes wf parts and frontier prints P1, and the frozen check only looks after each red commit; decided: three chained parts, removals first; why: the spec's Decisions deliver these lines as none parts, and removals after the reds would trip the frozen check
- 2026-12-01, Q2 (fable): US-1.AC2 trigger phrases; reproduced: no longer exist flags final-review-todo-parts US-1.AC3 only and stays silent on merge-quick and this spec; decided: no longer exist, stays deleted, stays removed, stays gone, a test fails if; why: the narrowest set that makes the AC's example and Manual check 3 true
- 2026-12-01, Q3 (fable): When and Then bounds; reproduced: both anchors give the same 8 lines over every old spec; decided: first whole word when up to the first ', then' (else the next then), Then is the rest after that then; why: the literal reading, smallest change
- 2026-12-01, Q4 (fable): bare none fixtures; reproduced: four expectations in parts-test and fix-lines-wf-test fail under the new rule; decided: change the bare none fixtures to valid kinds and the docs message, in the US-2.AC1 red commit; why: US-2.AC1 changes that contract, no assertion is dropped
- 2026-12-01, P2 (direct): skills/build/scripts/test/parts-test.sh may change: rows fixture P3 bare none to none (refactor)
- 2026-12-01, P2 (direct): skills/build/scripts/test/fix-lines-wf-test.sh may change: rmclash P3 and kinds F06 bare none to a valid kind, docs expected message to the US-2.AC1 text
- 2026-12-01, P2 (direct): skills/build/scripts/test/model-acs-test.sh may change: the model rule's Fix text (US-1.AC4) and the ac3 AC1 'when read' prints-nothing example (US-1.AC1), as the spec's Decisions allow
- 2026-12-01, Q5 (fable): Copy check step; reproduced: the repo tracks no Python file; decided: Step 5 does not run; why: its condition is false and P1 removes the step
- 2026-12-01, P1 Q6 (fable): check-mutation's wording-only refusal and its two cases; reproduced: switching the rule off lets a wording-only no grade stand, which asks for a wording test; decided: keep the rule and both cases, Fix becomes 'write no test for wording; grade the row yes.', spec removal line 2 drops check-mutation-test and Kept on purpose names the rule; why: existing behaviour stays and a printed Fix keeps its test
- 2026-12-01, P1 (direct): skills/build/scripts/test/check-mutation-test.sh may change: the two AC4 expected Fix texts to the new check-mutation Fix
- 2026-12-01, P1 Q7 (fable): wording cases in warn-log-test, warn-log-git-test, check-review-warnings-test are sample log lines; reproduced: wf warn-log and check-review treat the check name as opaque; decided: swap the samples to guard-patch lines, every assertion kept; why: these test what scripts save and print, which the spec keeps
- 2026-12-01, P1 (direct): skills/build/scripts/test/warn-log-test.sh, warn-log-git-test.sh and check-review-warnings-test.sh may change: sample check name wording to guard-patch
- 2026-12-01, P1 (direct): deleted by the approved spec's removal lines, no escalation (spec Decisions): wording-test, review-lanes-wording-test, mutate-copy-test, no-quick-test, decisions-code-review-test, test-reuse-test, behaviour-pass-test (whole files); wording cases in modes-test, shipped-modes-test, run-all-test, one-lane-files-test; gone/lacks/has checks in fix-lines-skills-test; old-ticket-build checks and tickets-folder fixtures in afk-loop-test, drop-build-afk-loop-test, drop-build-wf-test, final-gate-parts-test, fix-lines-wf-test, parts-test, delivers-part-test; the slice check in review-lanes-no-test-command-test; instruction checks in dup-test-helpers-test, state-machine-test, lint-helper-git-test; the decide.md bullet check in model-acs-test
- 2026-12-01, lead (afk): wf scope lists docs/work/test-dedupe/spec.md; it changed in 8d73ae2, the owner's spec-prep commit before this build began (its Manual check now names what the spec check prints, for this spec's Manual check 2); no part changed it
- 2026-12-01, P4 (fable): /direct Step 2 never says how a spec's Changes without a test lines become parts; reproduced: SKILL.md Step 2 says solo is one row holding every AC, and this run needed Q1; decided: one sentence in Step 2 plus spec wording line 3 extended, built as new last part P4 none (wording); why: the spec's Decisions already say a part delivers these lines, so this finishes P3 (preference 2)
- 2026-12-01, F01 (final-review): skills/build/scripts/test/model-acs-test.sh may change: add US-1.AC1 cases where the keyword and reads sit in the Given or the Then, which print nothing
- 2026-12-01, F02 (final-review): skills/build/scripts/test/model-acs-test.sh may change: add a US-1.AC4 case matching both the model and the wording rule, which prints the model line only
- 2026-12-01, F01 (final-review): skills/build/scripts/test/model-acs-test.sh may change: also add a case with a word between the keyword and reads (when the reviewer later reads it), which prints nothing
