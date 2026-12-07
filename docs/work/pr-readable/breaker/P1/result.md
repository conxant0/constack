# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | e5771da50f7ef750dde7801567e9415e49cdbc26 | yes | Dropped the `^\|` case from the outside-the-fold rule (a table row above the fold passes); check-affected-fold-test.sh failed on "outside: \| CSV export \| nothing \| ran it \|". |
| US-1.AC2 | 627af3ae070df73853318bba6e5c1088e266eaf2 | yes | Raised the block limit test from `flines > 12` to `flines > 13`; check-affected-block-test.sh failed on "13-line block". |
| US-1.AC3 | cf58431acacb69e87ee68af4e627f6eaa13766bc | no | Mutation: US-1.AC3.diff; bash skills/pr/scripts/test/check-affected-test.sh $HOME/.local/share/constack/venv/bin/python3 && bash skills/pr/scripts/test/check-affected-fold-test.sh $HOME/.local/share/constack/venv/bin/python3 && bash skills/pr/scripts/test/check-affected-block-test.sh $HOME/.local/share/constack/venv/bin/python3 && bash skills/pr/scripts/test/check-affected-ask-test.sh $HOME/.local/share/constack/venv/bin/python3 |
