# The behaviour sort stops waiving bugs on empty evidence: build index

Spec: docs/work/review-waivers/spec.md
Branch: feature/review-waivers
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | review-waivers | none | done 9a0de034 |
| F01 | check-review sentence names only what it checks | none | done 19c96a1f |
| F02 | merge origin/main, taking its deletions | none | done 9e37d3ef |
| F03 | TODOS wf-header line states only what is true | F02 | done 03bb942c |

## Open questions

none

## Parts

- P1: none (wording); files: skills/final-review/references/behaviour.md, skills/build/scripts/test/behaviour-pass-test.sh
- F01: none (wording); files: skills/final-review/references/behaviour.md, skills/build/scripts/test/behaviour-pass-test.sh; fixes: review.md ## Behaviour, line 1 (behaviour.md:25 check-review sentence)
- F02: none (removal); files: skills/build/scripts/mutate-copy, skills/build/scripts/test/mutate-copy-test.sh, skills/build/scripts/test/behaviour-pass-test.sh, skills/build/scripts/wf, skills/build/scripts/review-lanes; fixes: review.md ## OPEN 1 and 2, ## Structure line 1 (one merge commit `chore(removal): merge origin/main, taking its deletions`, made with git merge --no-ff origin/main; delete mutate-copy, mutate-copy-test.sh and behaviour-pass-test.sh; resolve wf to main's version exactly; review-lanes ends identical to main)
- F03: none (wording); files: TODOS.md; fixes: review.md ## OPEN 2 (replace the "wf header: it drifts from the code" line with: "wf header: `wf entry` is not listed (wf dispatch has it). Shrink the header to one usage line per subcommand and decide whether a check should fail when a dispatch subcommand has no header line (review-waivers final review, 2026-12-02).")

## Rulings
- 2026-12-01, P1 (direct): skills/build/scripts/test/behaviour-pass-test.sh may change: the pinned Sort Note line, to the new older rule (US-1.AC2)
- 2026-12-01, P1 (owner): skills/build/scripts/test/behaviour-pass-test.sh may change: the pinned Sort Finding line, to add the clause for an input the base cannot produce (US-1.AC3)
- 2026-12-01, P1 (afk): resumed an interrupted solo build; test(US-1.AC1): red (aeabee3) is kept, the build continues at US-1.AC1 green
- 2026-12-02, final-review (fable): behaviour finding behaviour.md:25, 'wf check-review fails any line that breaks this' overclaims the new counting rule; reproduced: overclaim.sh exits 0 on 'Common: no (measured: 0 of 47 reviews have Tries yet)'; decided: new US-1.AC4, reword the sentence to what check-review checks plus wording assertions, no checker change; why: the smaller change (pref 2), existing tests untouched (pref 3)
- 2026-12-02, final-review (fable): OPEN 1, stale base: main's 6b1798c deleted behaviour-pass-test.sh (only test of US-1.AC1-AC4), mutate-copy and mutate-copy-test.sh, and main's CLAUDE.md forbids wording tests; reproduced: git merge-tree origin/main HEAD -> 3 modify/delete conflicts and 1 in wf, main's wf check-spec rejects AC4 as wording; decided: merge origin/main taking its deletions, ACs become wording lines under Changes without a test; why: the repo's rules bind (pref 4); pick: merge, drop test, ACs to wording; chose: pick
- 2026-12-02, final-review (fable): OPEN 2, unplanned files from /encode-comments diffing two-dot against the moved main; reproduced: wf scope lists TODOS.md, mutate-copy, review-lanes, mutate-copy-test.sh, wf, and the TODOS line's 'review-waivers dropped the model-AC line' is false; decided: no reverts, F02's merge removes mutate-copy, its test and review-lanes from the diff, wf resolves to main's version exactly, F03 rewrites the TODOS line; why: the smaller change (pref 2)
- 2026-12-02, final-review (fable): Structure, behaviour-pass-test.sh:103-113 is a test of a skill's wording; reproduced: the block greps behaviour.md phrases; decided: no separate fix line, F02 deletes the whole file; why: the smaller change (pref 2)
- 2026-12-02, F02 (final-review): skills/build/scripts/test/behaviour-pass-test.sh may change: deleted whole, as test-bloat's removal line names it (owner chose, 2026-12-02)
- 2026-12-02, F02 (final-review): skills/build/scripts/test/mutate-copy-test.sh may change: deleted whole, as main's 6b1798c deleted it
- 2026-12-02, F02 (final-review): spec gains a removal line naming behaviour-pass-test, mutate-copy and mutate-copy-test, so /direct deletes them under its removal-line rule; F02 is one merge commit titled chore(removal)
- 2026-12-02, F02 (direct): merge took main's deletion of behaviour-pass-test.sh, mutate-copy and mutate-copy-test.sh, as the spec's removal line names; wf and review-lanes resolved to origin/main's version exactly
- 2026-12-02, F02 (afk): resumed an interrupted fix round; F02's merge 389d38f (origin/main d145d0f) is already on HEAD and wf and review-lanes equal d145d0f's version exactly, so no new commit; checked from its start 90915f6
- 2026-12-02, final (afk): origin/main moved past F02's merge (d145d0f -> 293d461, shared-scripts moves skills/build/scripts to skills/direct/scripts); git merge-tree HEAD origin/main conflicts only in TODOS.md, where main appended two lines after line 5 and F03 rewrote line 6; no fix line covers it, so /final-review decides whether to merge again
- 2026-12-02, final-review (fable): origin/main moved past F02's merge (d145d0f -> 293d461); reproduced: git merge-tree HEAD origin/main conflicts only in TODOS.md (both sides append after line 5), behaviour.md unchanged on main, merged tree passes test/run-all.sh; decided: no fix line, resolve TODOS.md at PR time keeping all three lines; why: the smaller change (pref 2)

