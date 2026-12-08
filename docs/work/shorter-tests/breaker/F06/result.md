# F06 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 9816e10 | yes | Dropped the `^` anchor from `review_re` in skills/direct/scripts/check-red-green.sh (partial match); check-red-green-fix-per-review-test.sh failed on subject 'chore: test(US-1.AC1): fix per review' (exit 0, want 1 and FAIL frozen) |
