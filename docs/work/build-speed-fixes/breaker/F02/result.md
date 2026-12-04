# F02 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC4 | d3c4fc10 | yes | pytest_cmd's pre sed strips only `(`, not `{` (check-red-green.sh:56), so the narrowed backend run keeps the group's open brace; check-red-green-frontend-mixed-group-test.sh failed: "both tests pass at the red commit" got OK red with a syntax error, and the guard got FAIL guard, a "syntax error" line and exit 1 |
