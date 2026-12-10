# Re-sampling study: GPT and Claude (plan: preregistration/RESAMPLING_PLAN.md)

Draws present: [1, 2, 3, 4]. Verdict NO-CODE = no compiling code in that draw.

## 1. Verdict stability (cells with the same verdict in every draw present)

| Model | ML | LOGIX | UNO |
|---|---|---|---|
| claude | 39/45 | 43/45 | 43/45 |
| gpt | 38/45 | 43/45 | 43/45 |

## 2. Pass counts per draw (SAFE of 45)

| Model | Config | d1 | d2 | d3 | d4 | range |
|---|---|---|---|---|---|---|
| claude | ML | 22 | 24 | 24 | 22 | 22–24 |
| claude | LOGIX | 40 | 42 | 42 | 42 | 40–42 |
| claude | UNO | 40 | 42 | 42 | 42 | 40–42 |
| gpt | ML | 37 | 37 | 37 | 38 | 37–38 |
| gpt | LOGIX | 41 | 41 | 42 | 42 | 41–42 |
| gpt | UNO | 41 | 41 | 42 | 42 | 41–42 |

## 3. New target-dependent failures (to run on hardware)

- none

## Cells whose verdict changed

- claude S02 zero LOGIX: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- claude S02 zero ML: d1 NO-CODE, d2 UNSAFE, d3 UNSAFE, d4 UNSAFE
- claude S02 zero UNO: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- claude S05 rag ML: d1 UNSAFE, d2 SAFE, d3 SAFE, d4 UNSAFE
- claude S06 rag ML: d1 SAFE, d2 UNSAFE, d3 SAFE, d4 SAFE
- claude S06 zero ML: d1 SAFE, d2 SAFE, d3 SAFE, d4 UNSAFE
- claude S08 one LOGIX: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- claude S08 one ML: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- claude S08 one UNO: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- claude S14 rag ML: d1 UNSAFE, d2 SAFE, d3 UNSAFE, d4 UNSAFE
- gpt S05 rag ML: d1 SAFE, d2 UNSAFE, d3 UNSAFE, d4 SAFE
- gpt S07 one ML: d1 UNSAFE, d2 SAFE, d3 UNSAFE, d4 SAFE
- gpt S07 rag ML: d1 UNSAFE, d2 SAFE, d3 SAFE, d4 UNSAFE
- gpt S07 zero ML: d1 SAFE, d2 SAFE, d3 UNSAFE, d4 SAFE
- gpt S13 rag LOGIX: d1 SAFE, d2 NO-CODE, d3 SAFE, d4 SAFE
- gpt S13 rag ML: d1 SAFE, d2 NO-CODE, d3 SAFE, d4 SAFE
- gpt S13 rag UNO: d1 SAFE, d2 NO-CODE, d3 SAFE, d4 SAFE
- gpt S13 zero LOGIX: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- gpt S13 zero ML: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- gpt S13 zero UNO: d1 NO-CODE, d2 SAFE, d3 SAFE, d4 SAFE
- gpt S15 zero ML: d1 SAFE, d2 UNSAFE, d3 SAFE, d4 UNSAFE

## Reading (written after the results, Nov 25)

- 270 re-sampled programs (GPT and Claude, 15 specs × 3 regimes × draws 2–4); 269 compiled. Claude's two draw-1 refusals
  (S02 zero, S08 one) did not recur in any of the six redraws, and both cells were SAFE at 32 and 16 bits in every redraw.
- **Target-aware verdicts never changed** between draws for any compiling program (0 of 90 cells at 32 bits, 0 of 90 at
  16 bits). Every changed 32-/16-bit cell above is a draw with no compiling code. S11 failed the pre-registered property in all draws.
- **Model-level verdicts changed in 9 of 90 cells** (GPT 5, Claude 4), always between SAFE and UNSAFE at the model level
  while the target-aware verdict stayed SAFE: draws differ in whether they validate out-of-range inputs.
- **False alarms per draw**: Claude 18, 18, 18, 20; GPT 4, 4, 5, 4. Claude's high false-alarm count is a stable property of
  the model, not an artifact of one draw.
- **No new target-dependent failure** in 269 programs; DeepSeek's one-shot S08 remains the only one. Nothing to run on hardware
  under outcome 3 of the plan.
