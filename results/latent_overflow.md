# Latent-overflow analysis (exploratory, added after the main results)

Target-aware inputs; CBMC --signed-overflow-check --conversion-check; failures inside the program's own code.

| Set | Config | Programs | With overflow | With narrowing conversion | Overflow but property holds |
|---|---|---|---|---|---|
| corpus (draw 1) | LOGIX | 165 | 0 | 0 | 0 |
| corpus (draw 1) | UNO | 165 | 1 | 0 | 0 |
| re-sampled draws | LOGIX | 269 | 0 | 0 | 0 |
| re-sampled draws | UNO | 269 | 0 | 0 | 0 |
| human | LOGIX | 15 | 0 | 0 | 0 |
| human | UNO | 15 | 0 | 0 | 0 |

Runs that did not finish: 0

## Programs with any finding

- deepseek/one/S08 UNO: property FAILS; arithmetic overflow on signed * in data__->DEMAND_PCT.value * (INT)4095 

## Positive controls (run Nov 25, not part of the corpus)

Three hand-written S01 variants whose safety property holds but which overflow on in-range inputs, checked with the same script:
- `scaled := level_raw * 100 / 1023` (INT): overflow flagged at 16 bits only, as expected.
- `big := INT_TO_DINT(level_raw) * 3000000` (DINT): overflow flagged at both 32 and 16 bits.
- `small := level_raw * 100` (wrap on store into INT): flagged at 32 bits as "overflow on signed type conversion".
So the analysis detects latent overflows, including wrap-on-store, at both widths, even when the property holds.

## Reading

Across 165 corpus programs, 269 re-sampled programs and 15 human programs, at 32 and 16 bits, the only integer overflow
on an input the specification allows is DeepSeek's one-shot S08 at 16 bits, which the property also catches. There is no
hidden class of latent overflows behind it: target-dependent arithmetic failures are rare in this corpus (1 of 434 compiling
LLM programs), and the dominant error of model-level verification is the false alarm, not the miss.
