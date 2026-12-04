# F01 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC4 | 671c7a8 | yes | pytest_cmd interpreter regex `[^ =]*/python3?` -> `[^ ]*/python3?` (takes PY=<path> as the interpreter); check-red-green-frontend-mixed-group-test.sh failed: OK red line lacks "test_new", both-pass case exits 0, guard case FAIL guard |
