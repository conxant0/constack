# Stop writing tests for removals and wording

Status: approved
Branch: feature/test-bloat
Base: origin/main
Date: 2026-12-01

## Problem

The workflow writes one failing test for every acceptance criterion. So a criterion that only says "the old prompt no longer exists", or "the instructions say to reuse a helper", becomes a test that fails only when someone types the old thing back in or rewords a sentence. The owner counts these as bloat: they cost an edit on every rewording and catch nothing a user would notice. In this repo they are about 400 of 3,200 test lines; in the app repo about 110 of the 922 test functions the last 30 PRs added. Three rules write them: "something we never want is a test", "every AC gets a test", and the wording check that asks for an assert on every rule sentence. Deleting the tests without changing those rules brings them back on the next spec.

## User stories

### US-1 The spec check sends removals and wording out of the AC list

As the owner, I want the spec check to flag an AC that could only become a stays-removed test or a wording test, so that it is written as a change without a test before anything is built.

- US-1.AC1: Given a spec whose only AC is `- US-1.AC1: Given the build instructions, when a builder reads the test step, then it says to import a helper.`, when the spec check runs, then it prints exactly one line, `<spec>:<line>: US-1.AC1 only says what a text says, which a test can only pin. Fix: move it under "## Changes without a test" as "- wording: <what the text now says>"; if code builds the text, name the code in the When (when the tool replies).`, and exits 1. The When alone decides, in any letter case: the text between `when` and `, then` is `read`, `it is read` or `they are read`, or holds one of the words builder, agent, reviewer, grader, helper, owner or model directly followed by `reads`. It prints nothing for `- US-1.AC2: Given a config with a bad mode, when the script reads the file, then it exits 2.`, for `- US-1.AC3: Given a page, when a customer reads it, then it shows the price.`, for `- US-1.AC4: Given the helper reads the config, when the script runs, then it exits 2.` for `- US-1.AC5: Given a step, when it runs, then the builder reads the log.` nor for `- US-1.AC6: Given a page, when the reviewer later reads it, then it shows the price.`
- US-1.AC2: Given a spec whose only AC is `- US-1.AC1: Given the skills folder, when it is listed, then the quick skill no longer exists and no instruction refers to it.`, when the spec check runs, then it prints exactly one line, `<spec>:<line>: US-1.AC1 only says a removed thing stays removed. Fix: move it under "## Changes without a test" as "- removal: <what goes>"; if the code removes it while running, say what the code does in the Then (then the installer deletes the link).`, and exits 1. The same line is printed when the text after `then` holds `no longer exist`, `stays deleted`, `stays removed`, `stays gone` or `a test fails if`, in any letter case. It prints nothing for `- US-1.AC2: Given a link whose target no longer exists, when the installer runs, then the link is deleted and it prints pruned.`
- US-1.AC3: Given a spec with a section `## Changes without a test` holding the three lines `- removal: the quick skill`, `- wording: the test step says to import a helper` and `- cleanup: tidy the folder`, when the spec check runs, then it prints exactly one line, `<spec>:<line>: this line under "## Changes without a test" does not start "- removal: " or "- wording: ". Fix: start it with one of them, followed by what changes, or write it as an AC if a user or caller would notice it break.`, and exits 1; the same line is printed for `- removal:` with nothing after it and for `- Removal: x`; with the third line removed it prints nothing and exits 0. The section ends at the next `## ` heading, blank lines in it are skipped, and a spec with no such section or an empty one prints nothing for it.
- US-1.AC4: Given a spec whose only AC is `- US-1.AC1: Given a CRM push request, when the agent answers, then it says it can't do that from this chat.`, when the spec check runs, then its one line ends `is judged by what the model says, which no test can run. Fix: put the rule under "## Changes without a test" as "- wording: <the rule the agent's text carries>", and write the AC on the eval (Given an answer that <breaks the rule>, when the eval grades it, then it fails); if the Then is only about what the code shows, name the code in the When (when the page shows the reply).` Each AC gets at most one line: the model rule first, then US-1.AC1's, then US-1.AC2's; so `- US-1.AC2: Given the rules, when the agent reads them, then the old line stays deleted.` prints US-1.AC1's line only, and `- US-1.AC1: Given any answer, when the agent reads it, then it says hi.` prints the model rule's line only. Flagged ACs print one line each, in file order.

### US-2 The build delivers a change without a test

As the owner, I want a part of the build to carry removals and wording changes with no test, so that the build and the review stop asking for one.

- US-2.AC1: Given an index whose Parts hold `- P1: US-1.AC1; files: a.sh` and `- P2: none (cleanup); files: b.sh`, when the parts check runs, then it prints exactly one line, `<index>:<line>: P2 says none (cleanup), but a line with no AC ids needs one of the kinds removal, wording, test isolation or refactor. Fix: write none (removal), none (wording), none (test isolation) or none (refactor), or list the AC ids it delivers.`, and exits 1; the same line, with its id and what it wrote, is printed for the fix line `- F01: none (cleanup); files: b.sh; fixes: review.md Structure 1`, for a bare `none` and for `none (Removal)`; with `none (removal)`, `none (wording)`, `none (test isolation)` or `none (refactor)` on `P2` or `F01` it prints nothing. A line that lists AC ids is not read by this rule.
- US-2.AC2: Given a branch where part `P2` is `none (removal)` and its one commit `chore(removal): old check` deletes a test file that existed at the base, with no `test(...)` commit, when the red and green check runs for `P2`, then it exits 0 and prints no `FAIL` line and no line about `P2` missing an AC.

## Changes without a test

- wording: the owner's code rule "Enforce with a check" reads: a rule we want held is a test or a lint rule that fails when it breaks; a test must fail for something a user or caller would notice (what the code returns, prints, saves or refuses); write no test for a removed thing staying removed, for the wording of a prompt, skill or doc, or for a constant equal to its own value.
- wording: /spec hard rule 3 keeps its opening words and adds that a removal and a change to what a text says are not ACs: they go under "Changes without a test". The spec template gets that section, and the builder check reports an AC of either kind.
- wording: /direct's test step applies to ACs only. A part or fix line marked `none (removal)` or `none (wording)` is built with no test, as one commit `chore(removal): <what>` or `docs(wording): <what>`. Deleting a test the spec's removal lines name is logged as a ruling and is not an escalation. /direct's index step puts the spec's removal lines on one `none (removal)` part and its wording lines on one `none (wording)` part, the removal part before an AC part that changes the same test file; solo builds the parts in index order.
- wording: the decision agent's Escalate list says the same: a test named in an approved spec's removal lines is already the owner's decision.
- wording: /final-review checks each line under "Changes without a test" against the branch diff and fails the verdict for one that did not happen. It lists as a structure finding a new test that only checks a removed thing is absent, the wording of a prompt, skill or doc, or a constant against its own value.
- wording: /encode-comments records a rule comment about a removal or about wording as unenforced instead of writing a test for it.
- wording: DECISIONS.md gets an entry dated 2026-12-01 with the reason for all of the above.
- removal: the wording check, everywhere: the mutate-copy script, the wording lane of the review lanes, the wording mode of the red and green check and of `wf mode`, the `wording=` line in the checks config, /direct's Copy check step, /final-review's Copy paragraph and its grading of SURVIVED lines, and every mention in /resolve, the builder check, install.sh and the README.
- removal: the tests of the wording check: wording-test, review-lanes-wording-test, mutate-copy-test, and the wording cases in shipped-modes-test, modes-test, run-all-test, one-lane-files-test, warn-log-test, warn-log-git-test and check-review-warnings-test.
- removal: stays-removed tests: no-quick-test (whole file); decisions-code-review-test (whole file); every `gone` and `lacks` check in fix-lines-skills-test with their self-tests; the checks that a reply or script never names the old ticket build in afk-loop-test, drop-build-afk-loop-test, final-gate-parts-test and fix-lines-wf-test; the "holds the word slice" check in review-lanes-no-test-command-test; the "still logs duplicated test helpers" check in dup-test-helpers-test.
- removal: test cases that feed in a leftover tickets folder, ticket file or old "Fix tickets" heading to show it is ignored, and the fixture guards that a tickets folder is absent, in drop-build-afk-loop-test, drop-build-wf-test, final-gate-parts-test, fix-lines-wf-test, afk-loop-test, parts-test and delivers-part-test.
- removal: tests that pin sentences of a skill, prompt or doc: test-reuse-test (whole file); behaviour-pass-test (whole file); every `has` check in fix-lines-skills-test with its self-tests (the description length check stays); the decision-agent bullet check in model-acs-test; the instruction checks in state-machine-test and dup-test-helpers-test; the helper-prompt and guard-step sentence checks in lint-helper-git-test.

## Decisions

- Testing seams: the spec check's and the parts check's printed lines and exit codes on throwaway spec and index files (US-1, US-2.AC1); the red and green check's lines and exit code on a throwaway git repo (US-2.AC2). The red and green check has never refused a deleted test; /direct's rule against it is text, and stays text.
- Scope of the spec check's two new rules: they read AC lines only (`- US-n.ACm:`), never Decisions, Out of Scope, Manual check or text inside backticks, the same as the model rule today. The removal rule reads only the text after `then`.
- The two rules are narrow on purpose. They catch the wordings that produced the tests being deleted; the builder check, a model reading the spec cold, catches the rest. Each `Fix:` names the way out for an AC about running code.
- "Changes without a test" lines carry no ids. A part delivers them as `none (removal)` or `none (wording)`, and the final review checks each line against the diff by reading.
- Existing tests that pin what these ACs change may change with them: the model rule's `Fix:` text and its "prints nothing" example for `when read` in model-acs-test, the fix-line kinds message in the parts tests, the `wf mode` usage line, and the script lists in run-all-test and one-lane-files-test.
- Approving this spec is the owner's decision to delete every test named under "Changes without a test". /direct logs each as a ruling and does not stop to ask.
- Kept on purpose: checks of a name that a script or a hand-off reads (one-lane-docs-test, the retro skill's first step, check-refs); every test of a `Fix:` message a script prints; tests of what a script prints, saves or refuses. Also kept: check-mutation's refusal of a "no" grade for a patch that changes only wording, with its two test cases; its Fix no longer names mutate-copy.
- A `wording=` line left in an overlay's checks config is treated as any unknown key is today.
- This spec uses its own new section. Until US-1.AC3 is built the spec check ignores that section.

## Out of Scope

- The app repo: deleting its stays-removed tests, its wording tests on fixed text, its constant and config-text tests, and changing its test rules. It gets its own spec there, after this one merges. Its snapshot files and its tests of text the code builds stay.
- A check that scans a branch's new tests for the banned kinds. The final review's reader does it (later, if they still appear).
- Rewriting old specs, tickets and reviews under docs/work that hold ACs of the banned kinds.
- Removing "a check's own test asserts the Fix: text": those tests check what a script prints.
- Giving the app repo's MCP tools an eval to replace the wording tests.

## Manual check

1. Run the test suite: every script passes, and there are fewer than the 50 that run today.
2. Run the spec check on the test-dedupe spec: it prints a wording line for US-2.AC1 and one for US-2.AC2.
3. Run the spec check on the final-review-todo-parts spec: it prints a removal line for US-1.AC3.
4. Search the skills for "mutate-copy": nothing is found.
5. Read the owner's code rule "Enforce with a check": it holds the three kinds of test not to write.
