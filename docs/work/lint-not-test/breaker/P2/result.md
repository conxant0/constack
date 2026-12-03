# P2 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | a2a519a9 | yes | edge value: test-re.sh `[^./]sh` -> `[^/]sh` makes `tests/lint-x.sh` a test file; guard-patch-lint-test.sh failed (AC1 exit 1, guard-patch line printed) |
| US-1.AC2 | a2c4aa0e | yes | missing case: dropped `\|[^/]*-test\.sh` from not_lint_sh in test-re.sh; guard-patch-lint-test.sh failed (AC2 [tests/lint-y-test.sh] exit 0, no guard-patch line) |
