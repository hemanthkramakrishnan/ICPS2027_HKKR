# Inter-coder agreement and mechanism codes

Reproduce: `python3 coding/agreement.py`. Manual: https://claude.ai/artifact/GV8rJPURi8M28EX9xc5pXz

## Agreement (before discussion)

- Cases coded by both: 13 of 65 (random 20% sample, fixed seed, stratified by setting)
- Raw agreement: 13/13 = 100% (exact 95% CI 75%–100%)
- Cohen's kappa: 1.00 (chance agreement 0.53; categories used: L, R)
- Low-confidence codes: author 0, coder 0
- Disagreements: none; codes changed in discussion: none

Caveat: the sample contains only R and L cases (by both coders), so agreement on W, Q, T, B and X is not tested; R follows mechanically from question 1, which limits what agreement on it shows.

## Final codes, by setting (all 65 cases)

| Setting | R | W | L | Total |
|---|---|---|---|---|
| Model-level | 34 | 0 | 10 | 44 |
| 32-bit target | 0 | 0 | 10 | 10 |
| 16-bit target | 0 | 1 | 10 | 11 |
| All | 34 | 1 | 30 | 65 |

## By specification

| Spec | Codes |
|---|---|
| S02 | R 2 |
| S03 | R 8 |
| S04 | R 3 |
| S05 | R 7 |
| S07 | R 7 |
| S08 | W 1 |
| S11 | L 30 |
| S14 | R 3 |
| S15 | R 4 |

R cases (model-level false alarms) by model: gpt 4, claude 18, deepseek 7, qwen 5

Reading: every L case is S11 under the pre-registered property; under the adjudicated property none of them is a failure. So, apart from the R false alarms, the only mechanism that makes generated code fail on a real target is W: one 16-bit wrap (DeepSeek, S08).
