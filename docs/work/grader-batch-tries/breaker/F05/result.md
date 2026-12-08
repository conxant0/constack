# F05 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC8 | d106f62 | yes | try-breaks collected only the last patch's files (`all="$files"` for `all="$all $files"`), so a rewrite of an earlier patch's file went unseen; all three cases in try-breaks-rewrite-test.sh failed |
