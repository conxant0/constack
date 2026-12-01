# Catch ACs that only a real model can prove: final review

Verdict: PASS
Spec: docs/work/model-acs/spec.md
Range: origin/main...8b0e76681039128952da9ff04dce12c83e47611e
Mode: full
Date: 2026-12-01

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | fee8953 | yes | exact line, full Fix text, the file's own line number, exit 1 |
| US-1.AC2 | 89a62e8 | yes | every phrase in mixed case, curly apostrophe, two phrases on one AC give one line |
| US-1.AC3 | 11baba2 | yes | rule-text ACs, page AC, Decisions and Out of Scope lines, all phrases in backticks: empty output, exit 0 |
| US-2.AC1 | 04dcd7d | yes | reads only the bullets under `## Escalate` in decide.md for the exact text |

## Full suite

LANE full: PASS start=1796121125 end=1796121209
LANE clean: PASS start=1796121125 end=1796121209 unset=<a vendor token>,<the public base URL>
LANE wording: PASS start=1796121125 end=1796121125

## Out of Scope

none

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered every file in `git diff --name-only origin/main...HEAD` (skills/build/scripts/wf `check_spec`, skills/build/references/decide.md, skills/build/scripts/test/model-acs-test.sh, the spec and index). Spot-checked caller: skills/build/scripts/wf:171 in `gate()` calls `check_spec "$f"` and prints its lines on failure, as the report says.

Safe because: check-spec only reads the spec file with awk and prints lines; no text from the spec is run as code, and the new awk variables are fixed literals. Proof: `bash /tmp/claude-1000/-home-lumbab-Developer-model-acs/981dc1b3-9394-4260-bfd3-79129b1d2eac/scratchpad/sec/proof.sh` (a spec whose AC holds `$(touch pwned1)`, `; touch pwned2` and an awk `system("touch pwned3")`) -> `exit=1`, `1` flagged line, `SAFE: no pwned file created`.

## Behaviour

none

### Notes

- skills/build/scripts/wf:140, an AC flagged for `the agent's search` that is rewritten word for word as the Fix's rule-text AC (then they say the agent's search keeps the earlier filters) is flagged again; quoting the phrase in backticks passes, but the Fix does not say so. Common: no (measured: 1 of 8 flagged ACs across 156 specs use the phrase). neither

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
