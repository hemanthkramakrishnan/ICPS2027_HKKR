# RO4: human reference programs against the AI programs (Nov 4, 2026)

Reproduce: `python3 verify/reference_verify_long.py`, `python3 verify/hw_outcomes.py --platform <p> --config LOGIX`
for the three 32-bit platforms, `python3 verify/score_uno.py`, `python3 verify/compare_reference.py`.
Per-specification detail: `reference_comparison.csv`. Version history and rules: `../reference/VERSIONS.md`.

## Verification (primary human set = latest version in git of each file; author's decision, Nov 4)

S01's latest version (e20523f) was revised after the author saw a verifier finding on an intermediate edit, and is
reported as revised after feedback. All three S01 versions are disclosed; the first-declared (8f3dbc5) and latest are both
SAFE in every configuration and on every platform, so no count below depends on the choice.

| | Human (15) | AI (180) |
|---|---|---|
| Compiles in MATIEC | 15/15 | 165/180 (92%) |
| Model-level SAFE (pre-registered S11 / adjudicated) | 10 / 11 (67% / 73%) | 121 / 131 (67% / 73%) |
| 32-bit SAFE | 13 / 14 (87% / 93%) | 155 / 165 (86% / 92%) |
| 16-bit SAFE | 13 / 14 (87% / 93%) | 154 / 164 (86% / 91%) |
| Model-level failures that are false alarms | 3 of 5 (S03, S04, S05) | 34 of 44 |

Human versions: the latest in git. For S02, S03 and S05 the author states that commit 7855289 was uploaded before
those programs were finished and checked, so the finished versions (6bc958c) are used; the AI programs got one attempt.
With 15 programs, one program is about 7 percentage points: the two columns do not differ meaningfully.

Specification-level contrasts:
- **S02**: the only human program with a failure inside the sensor range (32-bit and 16-bit verifiers; counterexample at
  level_raw = 1023 with the run command on). All 11 compiling AI programs for S02 are safe at 32 and 16 bits.
- **S11**: the human program fails the pre-registered property and passes the adjudicated one, exactly like all 10 AI programs,
  which supports the adjudication (the narrative, not the code, was ambiguous).
- **S08**: the human program uses REAL arithmetic and REAL_TO_INT; safe on every target. One AI program (DeepSeek one-shot) fails at 16 bits.
- **S03, S04, S05**: the human programs fail only at the model level, like 8, 3 and 7 of the 12 AI programs: the false-alarm
  pattern is not specific to AI-written code.

Writing time: 114 minutes for 15 programs (median 8, range 2–15). AI median response times were 6–102 s per program.

## Hardware (batch `ref`: 15 current files + S01 first version; 13,339 scans per platform)

| Platform | Scans = prediction | vs target-aware verifier | vs model-level verifier |
|---|---|---|---|
| TwinCAT 3 (PC) | 13,337 / 13,339 | 14 MATCH-SAFE, 2 MATCH-UNSAFE | 11 / 2 / 3 FALSE ALARM |
| Raspberry Pi (CODESYS) | 13,339 / 13,339 | same | same |
| P2CDS-622 (CODESYS) | 13,339 / 13,339 | same | same |
| Arduino Uno (16-bit) | 13,339 / 13,339 | same | same |

Counts over the 16 programs (pre-registered S11). No MISSED outcome on any platform. All 16 compiled on TwinCAT and both CODESYS targets.

**New vendor-semantics finding (S08 human):** at 30% and 70% demand the REAL value is exactly 1228.5 and 2866.5.
TwinCAT's REAL_TO_INT returned 1229 and 2867 (half away from zero); both CODESYS runtimes and MATIEC/the Uno returned
1228 and 2866 (half to even). Both are within the S08 tolerance, so no outcome changes; it is the second case, after the
S05 absolute value, where the vendor compilers and the translator the verifier uses read the language differently.
