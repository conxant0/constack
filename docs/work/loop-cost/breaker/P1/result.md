# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | d725690 | yes | wrong source: named_by searched only the test files the part changed (`git diff --name-only "$start" HEAD`) instead of `git ls-files`; check-red-green-helper-narrow-test failed in all four cases |
| US-1.AC2 | 25c5ca3 | no | Mutation: US-1.AC2.diff; bash skills/direct/scripts/test/check-red-green-helper-narrow-test.sh python3 && bash skills/direct/scripts/test/check-red-green-helper-full-test.sh python3 && bash skills/direct/scripts/test/check-red-green-skip-test.sh python3 |
| US-1.AC3 | 9f642e9 | no | Mutation: US-1.AC3.diff; bash skills/direct/scripts/test/check-red-green-helper-narrow-test.sh python3 && bash skills/direct/scripts/test/check-red-green-helper-full-test.sh python3 && bash skills/direct/scripts/test/check-red-green-skip-test.sh python3 |
