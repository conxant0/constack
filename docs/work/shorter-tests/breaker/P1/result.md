# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | d956226 | yes | check-red-green.sh: dropped the adds-only numstat condition so any fix per review commit passes (missing case) -> check-red-green-fix-per-review-test "fix per review changing a line" failed |
| US-2.AC1 | d36a4da | yes | dup-test-blocks: removed `export LC_ALL=C` (wrong default) -> dup-test-blocks-test "AC1 byte order by file list" failed |
| US-2.AC2 | 82d6707 | yes | dup-test-blocks: language group left out of the block key (rule not passed on) -> dup-test-blocks-test "AC2 one Python and one TypeScript test file" failed |
| US-2.AC3 | 9a998fc | yes | dup-test-blocks: removed the --log folder exists check (missing case) -> dup-test-blocks-test "AC3 missing --log dir" failed |
