# Does AI-Generated PLC Code Survive Real Hardware?

IEEE ICPS 2027. Measures whether verification verdicts for LLM-generated
IEC 61131-3 code predict behavior on physical controllers.

## Layout
- `specs/`      15 natural-language control specifications + safety properties
- `generated/`  LLM outputs, one folder per model/regime, never edited by hand
- `reference/`  15 human-written reference programs (RO4 arm)
- `harness/`    CBMC harnesses, one per spec
- `results/`    verdict tables, hardware logs, coding sheets
- `preregistration/` model selection fixed on Oct 14, 2026 and the re-sampling plan, both fixed before generation
- `generation/` generation script; `generated_draws/` draws 2-4 for GPT and Claude
- `verify/`     compile, verify, scoring and robustness scripts
- `hardware/`   packaging and readers for TwinCAT 3, CODESYS (Raspberry Pi, P2CDS-622) and Arduino Uno
- `arduino/`    Arduino Uno bench test and simulator for the S01 tank alarm (toolchain pilot)
- `pilot/`      toolchain pilot: tank-alarm Structured Text and CBMC harness
- `coding/`     failure-mechanism coding manual, coded sheets and agreement script
- `codesys/`    CODESYS IDE projects used on the Raspberry Pi and the AutomationDirect P2CDS-622

## Not included
- API keys (`.env`; see `.env.example`), OPC UA client certificates, the coding key
  that maps blinded case IDs to programs, CODESYS build caches, a screen recording,
  and the third-party OSCAT documentation PDF.
- Generated programs are published exactly as the models returned them.

## Toolchain
- MATIEC (github.com/beremiz/matiec): `autoreconf -i && ./configure && make`
- CBMC 5.95+: `apt install cbmc`; SAT solver CaDiCaL: `apt install cadical`

## Verify (Linux)
```
python3 verify/compile_all.py              # results/compile.csv
python3 verify/verify_all.py --jobs 2      # results/verify.csv (ML, LOGIX, UNO per program)
python3 verify/known_answer/run_known.py   # harness self-test, must print ALL MATCH
python3 verify/summarize.py                # results/summary.md, programs.csv, hardware_subset.csv
```

## Harness rule
Zero the function-block struct before init: `__CPROVER_array_set(&fb, 0);`
MATIEC's `__SET_VAR` skips writes when a variable's FORCE flag is set. An
uninitialized struct lets the checker choose "forced", freezing outputs and
producing spurious counterexamples.
