# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 40cd0ab | yes | Regraded: skills/direct/scripts/wf: plain In short lines counted but skip the word, ID and backtick checks (US-1.AC1.diff) -> FAIL in-short-plain-lines-test: US-1.AC1 [plain line, backtick] exit 0 |
| US-1.AC2 | e5aca15 | yes | skills/direct/scripts/wf: END bullet limit also flags fewer than 1 bullet, so a review with no In short section counts 0 bullets -> FAIL in-short-optional-test: US-1.AC2 review with no In short section: exit 1, want 0 with no output |
