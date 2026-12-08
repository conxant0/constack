# F04 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC6 | ca42445 | yes | Saving R1's reply url only after its resolve call succeeds (so a failed resolve loses the url) failed "resolve call fails" in skills/resolve/scripts/test/post-gh-fails-test.sh |
