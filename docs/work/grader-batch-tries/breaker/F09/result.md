# F09 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC8 | c668247 | yes | Dropped the removal of untracked patch files in try-breaks changed(); try-breaks-rewrite-test.sh failed "a command that writes the file a new-file patch adds is put back" (left ?? new.txt) |
