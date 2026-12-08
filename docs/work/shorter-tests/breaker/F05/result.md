# F05 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-2.AC6 | f239c40 | yes | `>=` for `>` in the vi.mock paren count hides the line after a one-line vi.mock; dup-test-blocks-vi-mock-test.sh (added in 1beae2a) failed: "a one-line vi.mock call then a copied block" |
