# Stop writing tests for removals and wording: final review

Verdict: FAIL
Spec: docs/work/test-bloat/spec.md
Range: origin/main...ded8a3baaa07fe2642032e682a68a5d5df3a7f43
Mode: full
Date: 2026-12-01

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 4e52435 | no | Mutation: mutations/US-1.AC1.diff; bash skills/build/scripts/test/model-acs-test.sh |
| US-1.AC2 | f4f7de7 | yes | Mutation reading the removal phrases on the whole line instead of the Then fails the r3 case. |
| US-1.AC3 | 98c0297 | yes | Bad kind, empty `- removal:`, `- Removal: x`, a blank line, two good lines and an empty section each pinned by exact output and exit code. |
| US-1.AC4 | b9d6daa | no | Mutation: mutations/US-1.AC4.diff; bash skills/build/scripts/test/model-acs-test.sh |
| US-2.AC1 | a167b5f | yes | P2 and F01 with `none (cleanup)`, bare `none`, `none (Removal)` flagged with the exact line; the four valid kinds print nothing. |
| US-2.AC2 | 0c044d2 (guard) | yes | Mutation patch adds a refusal of a deleted test file to check-red-green.sh, which the AC forbids; the test passes at origin/main and at d5d6ba2 (before the part), so the AC was true before. |

- US-1.AC1: Matching "<builder|agent|...> reads" anywhere in the line instead of only in the When still passes the full suite (`test/run-all.sh`, measured), so "the When alone decides" is untested: with the patch, `- US-1.AC1: Given the helper reads the config, when the script runs, then it exits 2.` prints the wording line and exits 1; at HEAD it prints nothing, exit 0.
- US-1.AC1 (second gap): letting one word sit between the keyword and "reads" (`(builder|...|model)( [a-z]+)? reads`) also passes model-acs-test.sh, so "directly followed by reads" is untested: `- US-1.AC1: Given a page, when the reviewer later reads it, then it shows the price.` prints nothing at HEAD.
- US-1.AC4: Testing the wording rule before the model rule still passes: o1 has no AC that matches both, so "the model rule first, then US-1.AC1's" is untested. With the patch, `- US-1.AC1: Given any answer, when the agent reads it, then it says hi.` prints the wording line; at HEAD it prints the model line.

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

```
LANE full: PASS start=1796136094 end=1796136136
LANE clean: PASS start=1796136094 end=1796136136 unset=VENDOR_TOKEN,PUBLIC_BASE_URL
LANE wording: PASS start=1796136094 end=1796136094
```

The wording lane ran the installed (main) review-lanes; this branch changes no Python file, so it had nothing to check.

## Out of Scope

none

`wf scope` lists docs/work/test-dedupe/spec.md: commit 8d73ae2, the owner's spec-prep commit before the index, rewrites that spec's Manual check step 1 only (no AC), as the index's Rulings record. It is not the excluded "rewriting old specs ... that hold ACs of the banned kinds".

Changes without a test, each checked against the diff (all happened): CLAUDE.md "Enforce with a check" holds the three kinds; /spec rule 3, the spec template and builder-check.md carry the section; /direct Step 4 builds `none (removal)`/`none (wording)` lines with no test and Step 2 puts them on their own parts, removal first; decide.md's Escalate list names the approved spec's removal lines; /final-review steps 5, 5b, 8 check the lines and list banned new tests; /encode-comments records removal and wording rules as unenforced; DECISIONS.md has the 2026-12-01 entry; mutate-copy, the wording lane, check-red-green's wording mode, `wf mode wording` (now `usage: wf mode delivers|guard-patch`, exit 2), `wording=` in checks.conf, /direct's Copy check, /final-review's Copy paragraph and install.sh's chmod entry are gone (/resolve, builder-check.md and README.md never named the wording check at origin/main); the named test files and cases are deleted.

## Structure

`wf size`: none

none

## Security

none

Finder coverage: all 48 files in `git diff --stat origin/main...HEAD`; changed source: wf `check_spec()`, `parts()`, `mode` dispatch; check-red-green.sh `wording()` and its mode line; review-lanes argument parsing and `lane_wording()`; check-mutation's Fix echo; mutate-copy (deleted); install.sh chmod line; checks.conf. Spot-checked caller: skills/build/scripts/wf:516 (`check-spec` dispatches to `check_spec "$1"`, as reported).

Safe because: the new check-spec and parts rules only match spec and index text in awk and print it as a `printf` argument; nothing from those files is run, used as a format string, or used as a path. Proof: `bash /tmp/tb-probe/sec-proof.sh` (feeds `$(touch /tmp/tb-pwned)`, backticks and `%n` through an AC, a "Changes without a test" line and a part line) -> both checks print the text as written (`P1 says none ($(touch /tmp/tb-pwned)) %n ...`), exit 1, and `SAFE: /tmp/tb-pwned not created`.

## Behaviour

none

### Notes

- skills/build/scripts/wf:430: a Parts line with no AC ids that does not start with lowercase `none` (`None (cleanup)`, `removal`) gets no kinds line, exit 0. Common: no (measured: 0 of 29 real Parts lines under docs/work). older
- skills/build/scripts/wf:144: an AC whose Given holds an unquoted "when" (`Given a step that runs when asked, when it is read, then it says X.`) is not flagged, because the When starts at the first "when" (index ruling Q3). Common: no (measured: 0 of 153 real ACs change result; 15 hold two or more "when"). older

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

F01 US-1.AC1's test covers "the When alone decides": fixes US-1.AC1
F02 US-1.AC4's test covers the model rule coming before the wording rule: fixes US-1.AC4

## OPEN

none
