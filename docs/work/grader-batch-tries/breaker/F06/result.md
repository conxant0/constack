# F06 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC6 | 3ff2d91 | yes | Usage check tested `[ -n "$1" ]` only (whitespace-only command let through); try-breaks-test.sh failed "AC6: a test command of only whitespace" |
