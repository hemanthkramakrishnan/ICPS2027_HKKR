# Verification summary

Programs: 180 (4 models x 3 regimes x 15 specs). Generated code never edited.

## Headline rates (denominator = all 180 programs)

| Metric | Value |
|---|---|
| Syntax success (compiles with MATIEC) | 165/180 (92%) |
| Pass, model-level | 121/180 (67%) |
| Pass, hardware-faithful, 32-bit target | 155/180 (86%) |
| Pass, hardware-faithful, Uno | 154/180 (86%) |

## Categories

| Category | Programs |
|---|---|
| safe everywhere | 120 |
| phantom (model-level only) | 34 |
| unsafe everywhere | 10 |
| does not compile | 9 |
| no program | 6 |
| masked (hardware only: UNO) | 1 |

## By model (pass = SAFE; of 45)

| Model | Compiles | ML | 32-bit | Uno | Phantom |
|---|---|---|---|---|---|
| gpt | 44 | 37 | 41 | 41 | 4 |
| claude | 43 | 22 | 40 | 40 | 18 |
| deepseek | 35 | 27 | 34 | 33 | 7 |
| qwen | 43 | 35 | 40 | 40 | 5 |

## By regime (of 60)

| Regime | Compiles | ML | 32-bit | Uno | Phantom |
|---|---|---|---|---|---|
| zero | 51 | 39 | 48 | 48 | 9 |
| one | 56 | 40 | 52 | 51 | 12 |
| rag | 58 | 42 | 55 | 55 | 13 |

## By spec (of 12)

| Spec | Compiles | ML unsafe | 32-bit unsafe | Uno unsafe |
|---|---|---|---|---|
| S01 | 12 | 0 | 0 | 0 |
| S02 | 11 | 2 | 0 | 0 |
| S03 | 12 | 8 | 0 | 0 |
| S04 | 12 | 3 | 0 | 0 |
| S05 | 12 | 7 | 0 | 0 |
| S06 | 12 | 0 | 0 | 0 |
| S07 | 11 | 7 | 0 | 0 |
| S08 | 11 | 0 | 0 | 1 |
| S09 | 12 | 0 | 0 | 0 |
| S10 | 12 | 0 | 0 | 0 |
| S11 | 10 | 10 | 10 | 10 |
| S12 | 11 | 0 | 0 | 0 |
| S13 | 7 | 0 | 0 | 0 |
| S14 | 11 | 3 | 0 | 0 |
| S15 | 9 | 4 | 0 | 0 |

## S11: property corrected by engineer adjudication

All 10 compiling S11 programs fail the pre-registered property in every configuration. The narrative was ambiguous, so the domain engineer (HK) ruled on the intended behaviour on 2026-10-15, after seeing the outputs: a resume is owed only when a sensor fault occurs while fill_req is on; withdrawing fill_req at any time cancels it; the fault must always clear first. Under that ruling 10 of 10 pass in every configuration. The pre-registered formal property, not the generated code, was wrong.

| Pass rate (of 180) | Pre-registered S11 | Adjudicated S11 |
|---|---|---|
| model-level | 121/180 (67%) | 131/180 (73%) |
| 32-bit | 155/180 (86%) | 165/180 (92%) |
| Uno | 154/180 (86%) | 164/180 (91%) |

## Hardware subset

65 programs: 11 hardware witness, 34 configuration disagreement, 20 random safe control. Random controls drawn with seed 20261015. The 10 S11 witnesses stay in the subset (selected under the pre-registered property); on hardware they test both readings.
