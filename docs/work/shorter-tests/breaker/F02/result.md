# F02 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC2 | 86f2572 | yes | xit/xdescribe/xtest guard in check-red-green.sh also treats digits and `_` as letters (US-1.AC2.diff); check-red-green-marker-edge-test.sh failed on `_xit(1)` and `2xdescribe(1)` |
