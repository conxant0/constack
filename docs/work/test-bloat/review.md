# Stop writing tests for removals and wording: final review

Verdict: PASS
Spec: docs/work/test-bloat/spec.md
Range: origin/main...3009e10cd8b1da0e7feede9de923432d7345972a
Mode: delta since ded8a3baaa07fe2642032e682a68a5d5df3a7f43
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 4e52435, 8484da3 (guard) | yes | Guard patch matches "<keyword> reads" on the whole line instead of the When: w3 US-1.AC3 and US-1.AC4 now print the wording line, FAIL (measured). Allowing one word before reads also fails w3 US-1.AC5 (measured). w2 pins every keyword and the three bare forms in mixed case. |
| US-1.AC2 | f4f7de7 | yes | Re-judged (model-acs-test.sh changed): r2 pins each phrase in mixed case; reading the phrases on the whole line instead of the Then fails r3. |
| US-1.AC3 | 98c0297 | yes | Re-judged (model-acs-test.sh changed): bad kind, empty `- removal:`, `- Removal: x`, a blank line, two good lines, an empty section, and the Decisions lines after the section each pinned by exact output and exit code. |
| US-1.AC4 | b9d6daa, 080efd4 (guard) | yes | Guard patch tests the wording rule before the model rule: o1 US-1.AC4 prints the wording line instead of the model line, FAIL (measured). |
| US-2.AC1 | a167b5f | yes | Re-judged (P2's files include the changed test folder): P2 and F01 with `none (cleanup)`, bare `none`, `none (Removal)` flagged with the exact line; the four valid kinds print nothing. |
| US-2.AC2 | 0c044d2 (guard) | yes | Re-judged (P2's files include the changed test folder): the mutation patch adds a refusal of a deleted test file to check-red-green.sh, which the AC forbids; the test passes at origin/main and before the part, so the AC was true before. |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

```
LANE full: PASS start=1796142132 end=1796142180
LANE clean: PASS start=1796142132 end=1796142180 unset=VENDOR_TOKEN,PUBLIC_BASE_URL
LANE wording: PASS start=1796142132 end=1796142132
```

The wording lane ran the installed (main) review-lanes; this branch changes no Python file, so it had nothing to check.

## Out of Scope

none

`wf scope` lists docs/work/test-dedupe/spec.md: commit 8d73ae2, the owner's spec-prep commit before the index, rewrites that spec's Manual check step 1 only (no AC), as the index's Rulings record. It is not the excluded "rewriting old specs ... that hold ACs of the banned kinds". The fix work in ded8a3b..HEAD touches only model-acs-test.sh, one comment line in review-lanes, and docs/work/test-bloat.

Changes without a test: checked in the full review at ded8a3b (all happened); the fix work changes none of them.

## Structure

`wf size`: none

none

## Security

none

Finder coverage: all 7 files in `git diff --stat ded8a3b...HEAD`; changed source: review-lanes header comment only (no statement changed); callers opened: skills/final-review/SKILL.md:27, review-lanes-test.sh, review-lanes-no-test-command-test.sh, install.sh:30, test/one-lane-files-test.sh:10. Spot-checked caller: skills/final-review/SKILL.md:27 runs `review-lanes <index> <BASE>`, and review-lanes lines 1-8 still check its arguments as before.

Safe because: the new check-spec and parts rules only match spec and index text in awk and print it as a `printf` argument; nothing from those files is run, used as a format string, or used as a path. Proof (re-run at HEAD, the fix diff does not touch wf): `bash /tmp/tb-probe/sec-proof.sh` -> both checks print the injected text as written (`P1 says none ($(touch /tmp/tb-pwned)) %n ...`), exit 1, and `SAFE: /tmp/tb-pwned not created`.

## Behaviour

none

### Notes

- skills/build/scripts/wf:430: a Parts line with no AC ids that does not start with lowercase `none` (`None (cleanup)`, `removal`) gets no kinds line, exit 0. Common: no (measured: 0 of 29 real Parts lines under docs/work). older carried from ded8a3b
- skills/build/scripts/wf:144: an AC whose Given holds an unquoted "when" (`Given a step that runs when asked, when it is read, then it says X.`) is not flagged, because the When starts at the first "when" (index ruling Q3). Common: no (measured: 0 of 153 real ACs change result; 15 hold two or more "when"). older carried from ded8a3b
- skills/build/scripts/review-lanes:27: review-lanes stopped with INT or TERM mid-run exits 2 with no output and leaves both suite commands running (probe `bash /tmp/tb-beh/lanes.sh` -> `rc=2`, `sleepers: 2`). Common: no (measured: 0 of 3 files that run review-lanes send it INT or TERM). older

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
