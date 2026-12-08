# F02 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC3 | 7b86f53 | yes | try-breaks resets bad=0 on a caught patch (exit code follows the last patch only); "AC3: a missed patch before a caught one exits 1" failed with exit 0 |
