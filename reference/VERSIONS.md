# Reference programs (RO4): versions and verdicts

Rules (agreed Nov 2, 2026): the first version the author declares done is the primary result, judged like the
AI programs (one attempt, no feedback). Fixes are allowed only for compiler messages (MATIEC or CODESYS), each
logged here and reported as a second, labelled result. No fixes from verifier findings.

Verdicts: model-level / 32-bit target / 16-bit target (verify/run_reference.py).

| Spec | First version (commit) | First-version result | Compile-fix version (commit) | What was fixed | Compile-fix result |
|---|---|---|---|---|---|
| S01 | 8f3dbc5 (Nov 2, 21:22) | SAFE / SAFE / SAFE | e20523f | Edited in 7855289 without a compiler reason (UNSAFE / UNSAFE / UNSAFE in range); then corrected in e20523f after the author saw the UNSAFE verdict, so this version is revised after verifier feedback | SAFE / SAFE / SAFE (revised after feedback) |
| S02 | 7855289 (Nov 2, 22:26) | does not compile (MATIEC: `END_IF` without `;`) | 6bc958c | `END_IF;`; chained comparison `raw_min > level_raw < raw_max` rewritten (rejected by CODESYS) | UNSAFE / UNSAFE / UNSAFE (in-range counterexample) |
| S03 | 7855289 | does not compile (`END_IF` without `;`, twice) | 6bc958c | `END_IF;` | UNSAFE / SAFE / SAFE (model-level only, out-of-range flows) |
| S04 | 7855289 | UNSAFE / SAFE / SAFE (model-level only, out-of-range input; fail-safe trip) | — | — | — |
| S05 | 7855289 | does not compile (`=` instead of `:=`) | 6bc958c | `:=` via an IF; variable `dev` renamed `dev_val` | UNSAFE / SAFE / SAFE (model-level only, out-of-range inputs) |
| S06 | a8e52b1 (Nov 3, 00:46) | SAFE / SAFE / SAFE | — | — | — |
| S07 | a8e52b1 | SAFE / SAFE / SAFE | — | — | — |
| S08 | a8e52b1 | SAFE / SAFE / SAFE (first run reported ERROR: a verifier-harness gap, not the program; see note) | — | — | — |
| S09 | a8e52b1 | SAFE / SAFE / SAFE (6ff6e26 only fills in the date and time: administrative) | — | — | — |
| S10 | b18e649 (Nov 3, 19:40) | SAFE / SAFE / SAFE | — | — | — |
| S11 | b18e649 | UNSAFE / UNSAFE / UNSAFE under the pre-registered property; SAFE under the adjudicated S11 property (same pattern as all 10 AI programs) | — | — | — |
| S12 | b18e649 | SAFE / SAFE / SAFE | — | — | — |
| S13 | b18e649 | SAFE / SAFE / SAFE | — | — | — |
| S14 | b18e649 | SAFE / SAFE / SAFE | — | — | — |
| S15 | b18e649 | SAFE / SAFE / SAFE (941252b fills in date and time: administrative) | — | — | — |

Decided Nov 4 (author): the primary result for every specification is the latest version in git. For S01 that is e20523f,
labelled revised after verifier feedback; 8f3dbc5 (first declared, SAFE) and 7855289 (UNSAFE) are reported as history.
S01 history: 8f3dbc5 SAFE -> 7855289 UNSAFE (edit) -> e20523f SAFE (after verifier feedback). Report all three; the comparison uses the primary (latest) version.
Note: the IEC 61131-3 standard requires `END_IF;`. MATIEC enforces it; CODESYS and TwinCAT accept it without.
Note (Nov 3): S08 is the first program in the study to use REAL_TO_INT. MATIEC's rounding helper calls iec_lib_fmod,
which the library declares but leaves to the runtime, so CBMC stopped with "missing function body". The harness now
defines it (verify/verify_all.py). No AI program calls REAL_TO_INT (no ERROR verdicts in results/verify.csv), so the
AI results are unaffected; spot-checks of claude/zero/S08 (ML) and deepseek/one/S08 (32-bit, 16-bit) reproduce SAFE, SAFE, UNSAFE.

Nov 3: all 15 written. Hardware batch `ref` (hardware/REF_RUN_SHEET.md) runs the 15 current files plus S01 as first
declared (reference/versions/S01_v1.st = 8f3dbc5, verified SAFE / SAFE / SAFE again), so both S01 versions get hardware results.

Nov 4: hardware batch `ref` complete on all four platforms; results in ../results/reference_comparison.md.

Nov 10 (author): the S02, S03 and S05 files in 7855289 were uploaded before those programs were finished and checked;
they were not declared done. The finished versions are 6bc958c, which are the primary results. The comparison therefore
uses the latest version of every file and no longer scores 7855289 as a first attempt.
