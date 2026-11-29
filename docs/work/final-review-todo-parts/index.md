# Final review writes fix lines, not ticket files: build index

Spec: docs/work/final-review-todo-parts/spec.md
Branch: feature/final-review-todo-parts
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | wf parts, scope and final gate read fix lines | none | done 8ed99fb7 |
| P2 | red/green check on a fix line | none | done f145a996 |
| P3 | afk-loop routes fix rounds and starts after the spec | none | done ecac8e39 |
| P4 | skill texts write and build fix lines | none | done 65abc87d |

## Open questions

- Q1: US-3.AC1 covers an index with `## Parts`, a tickets folder and a todo F row. Which lane does afk-loop pick for `## Parts` plus a tickets folder with no todo F row (existing afk-loop-test pins `/build`), or with an F row left `doing` after a crash? Answer: /direct when the index has `## Parts` and either no tickets folder or an F row that is todo or doing; otherwise /build as today. Same rule for `wf gate --final`; the existing no-F-row test cases stay. US-3.AC1 reworded. (fable)
- Q2: US-1.AC6 says a changed file named nowhere "is printed with a `Fix:`". Does `wf scope` add the `Fix:` on every line (existing wf-test pins the line without one), or only for an index with `## Parts`? Answer: only an index with Parts lines gets a part-worded line ending in a `Fix:`; a ticket-only index keeps today's exact line and wf-test.sh's pins stay. Out of Scope line added. (fable)
- Q3: US-1.AC5 makes `none (<kind>)` need one of three kinds. Does that check apply to F lines only, or to any part line? The existing parts-test has `- P3: none; files: c.sh` (bare `none`, no kind) and pins its output exactly. Answer: F lines only: `none (<kind>)` on an F line with a kind other than removal, test isolation or refactor fails; bare `none` stays accepted everywhere and P lines are not checked. (fable)
- Q4: US-1.AC4 allows an AC on two lines when the other is done "whichever comes first"; the Decisions say "every earlier line holding it is done". What does `wf parts` say when the other line is `doing`? Answer: an AC on several lines is accepted only when at most one of those lines is not done (todo, doing and blocked count as not done), whatever the order; else today's `is listed under X and Y` line. Decisions line reworded. (fable)
- Q5: The final-review description, its hard rule 2 and step 1 still say "fix tickets", "/build" and "every ticket"; CLAUDE.md step 5 says "Failures become fix tickets back through /build". Are those rewordings in scope for this change? Answer: reword every sentence in skills/final-review/SKILL.md that routes fixes to /build or names a ticket file or the fix ticket template (description, hard rule 2, step 1 at least), keeping `## Fix tickets` and `(fixed in F<nn>)`; the description stays at most 246 characters. CLAUDE.md and README.md stay; Out of Scope line and TODOS entry added. (fable)

## Parts

- P1: US-1.AC4, US-1.AC5, US-1.AC6, US-3.AC2; files: skills/build/scripts/wf, skills/build/scripts/test/parts-test.sh, skills/build/scripts/test/final-gate-parts-test.sh, skills/build/scripts/test/wf-test.sh, skills/build/scripts/test/fix-lines-wf-test.sh
- P2: US-2.AC3, US-2.AC4; files: skills/build/scripts/check-red-green.sh, skills/build/scripts/test/fix-lines-red-green-test.sh
- P3: US-3.AC1, US-5.AC1; files: skills/build/scripts/afk-loop, skills/build/scripts/test/afk-loop-test.sh
- P4: US-1.AC1, US-1.AC2, US-1.AC3, US-2.AC1, US-2.AC2, US-4.AC1, US-5.AC2; files: skills/final-review/SKILL.md, skills/final-review/references/test-only-fix.md, skills/final-review/assets/fix-ticket-template.md, skills/resolve/SKILL.md, skills/direct/SKILL.md, skills/spec/SKILL.md, skills/build/scripts/test/fix-lines-skills-test.sh

## Rulings
- 2026-11-29, Q1 (fable): afk-loop and gate lane for Parts + tickets folder; decided: /direct when no tickets folder or an F row todo/doing, else /build as today; why: existing behaviour stays (pref 3)
- 2026-11-29, Q2 (fable): wf scope Fix:; decided: only for an index with Parts lines; why: existing behaviour stays (pref 3)
- 2026-11-29, Q3 (fable): none kinds; decided: F lines only, bare none accepted; why: existing behaviour stays (pref 3)
- 2026-11-29, Q4 (fable): AC on several lines; decided: allowed when at most one holding line is not done, any order; why: smaller change satisfying every AC4 case (pref 2)
- 2026-11-29, Q5 (fable): stale /build wording; decided: reword final-review SKILL.md only, CLAUDE.md and README stay with TODOS entry; why: smaller change (pref 2)
- 2026-11-29, quality review (lead): lane rule duplicated in afk-loop and wf gate --final; fixed with one wf lane subcommand (P1 b0f0bd1, P3 d9d66fb); re-review pass
- 2026-11-29, P1 (direct): skills/build/scripts/test/fix-lines-wf-test.sh may change: wf lane cases added by quality fix b0f0bd1, additions only
