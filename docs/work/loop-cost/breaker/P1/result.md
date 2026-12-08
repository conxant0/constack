# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | d725690 | yes | wrong source: named_by searched only the test files the part changed (`git diff --name-only "$start" HEAD`) instead of `git ls-files`; check-red-green-helper-narrow-test failed in all four cases |
| US-1.AC2 | 25c5ca3 | yes | missing case: the "a test names it" flag was not reset for each changed helper (US-1.AC2.diff); check-red-green-helper-two-test failed on regrade |
| US-1.AC3 | 9f642e9 | yes | wrong source: HEAD skip keyed on "no --part-tests" instead of "full run" (US-1.AC3.diff); check-red-green-head-skip-test failed on regrade |
