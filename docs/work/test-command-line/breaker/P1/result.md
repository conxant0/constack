# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | a7e304e0 | yes | US-1.AC1.diff (`${after#*'`'}` to `${after##*'`'}`, so a note ending in a backtick passes and the suite runs) fails review-lanes-trailing-backtick-test.sh (exit 0, suite ran, no Fix: line) |
