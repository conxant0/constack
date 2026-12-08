# F08 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC7 | 39ded73 | yes | Skipping only `FAILED (errors` summaries (partial match of `^FAILED \(`) made `FAILED (failures=1)` and `FAILED (unexpected successes=1)` caught; try-breaks-load-fail-test.sh failed both new cases |
