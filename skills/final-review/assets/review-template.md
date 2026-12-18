# <Feature title>: final review

Verdict: PASS | FAIL
Spec: <spec path | none>
Range: <BASE>...<HEAD sha>
Mode: full | delta since <PREV sha>
Date: <YYYY-MM-DD>

## In short

<1-3 concise plain-English bullets: verdict, next step for the owner, and anything notable.>

## Missing proof

<Each AC lacking a real test or passing verify check. "none" if none.>

## Full suite

<One sentence on whether clean-checkout (and full, if clean failed) passed, plus failure tails only when failing.>

## Out of Scope

<Any Out of Scope item built anyway, or missing Changes without a test item. "none" if none.>

## Security

<Confirmed findings, or "none".>

Safe because: <the key safety invariant>. Proof: `<command>` -> <output, or "unproven">.

## Behaviour

<Reproduced blocking bugs: file:line, trigger state, observed vs expected, probe + output. "none" if none.>

### Notes

<Pre-existing or minor edge-case notes. "none" if none.>

## Verify

<"not run: no verify skill", the missing-skill line from `wf verify-skill`, or one row per observable AC (`<AC id>: pass | fail | unreachable | not run | not observable` + concise evidence).>

## PR notes

<Non-blocking observations worth a look. "none" if none.>

## Fix lines

<One line per fix: `F01 <title>: fixes <AC id or finding>`. "none" if PASS.>

## OPEN

<Escalations or design-level questions for the user. "none" if none.>
