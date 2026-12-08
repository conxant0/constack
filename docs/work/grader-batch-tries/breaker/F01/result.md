# F01 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 46d81c9 | yes | skills/direct/scripts/try-breaks: looks for a FAIL line before checking the exit code (partial match), so `echo 'FAIL: x'; exit 0` is `caught` -> try-breaks-test.sh "FAIL AC1: a command that prints FAIL: x and exits 0 is missed" |
