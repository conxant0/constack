# F03 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC5 | 0412ec6 | yes | Moved the does-not-apply check before the uncommitted-changes check in try-breaks; try-breaks-test.sh failed "AC5: a touched file whose uncommitted change also stops the patch applying gets the uncommitted-changes line" |
