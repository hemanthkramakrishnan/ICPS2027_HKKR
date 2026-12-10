# Generating the corpus (run on your PC)

Standard library Python only. Nothing to install beyond Python 3.9+.

## 0. Freeze the inputs first (once, before the first real call)

- **Specs.** Read `specs/SPECS.md` as an engineer. If you change anything, edit `specs/build_specs.py`
  and run `py specs\build_specs.py`. After the first real generation call the specs are frozen.
- **Models.** Open `generation/models.json` and set each `"model"` to the exact current model ID from
  each provider's console (OpenAI, Anthropic, DeepSeek, Alibaba DashScope for Qwen). These are
  pre-registered: once the first real call is made, do not change them.
- Save a copy of both files with today's date in `preregistration/` as the pre-registration record.

## 1. Check the prompts (free, 1 minute)

```
cd plc-hw-gap\generation
py generate.py --dry-run
```
Open `generated\_prompts\S01_zero.txt` and `S01_one.txt`. That is exactly what every model sees.

## 2. Put your keys in a .env file (once)

1. In the `plc-hw-gap` folder, copy `.env.example` and rename the copy to exactly `.env`.
   (In File Explorer, turn on View > Show > File name extensions so Windows doesn't secretly
   name it `.env.txt`. The scripts accept `.env.txt` anyway.)
2. Open `.env` in Notepad and paste each key after its `=` sign. Save.
3. Check: `py list_models.py` should print `keys loaded from ...\.env` and list models for all four.

`.env` is in `.gitignore`, so it is never committed. Never paste keys into any other file.

## 3. Smoke test: one call per model (4 calls)

```
py generate.py --specs S01 --regimes zero
```
Check that `generated\<model>\zero\S01.st` exists for all four and looks like Structured Text.
These are real data (same prompt as the full run), not throwaway tests.

## 4. Run regimes 1 and 2 (no OSCAT needed)

```
py generate.py --regimes zero one
```
15 specs x 4 models x 2 regimes = 120 calls, roughly 30-60 minutes (reasoning models are slower). It is resumable: if anything
stops, run the same command again and it continues where it left off. Models whose key is not set
are skipped, so you can run them one at a time.

## 5. Regime 3 (retrieval) needs OSCAT

- Download **OSCAT BASIC** from oscat.de (free). Get the version that comes as a text export
  (`.EXP`, CODESYS 2.3 export) or any version with `.st` source.
- Put the file(s) in `generation\rag_corpus\`. The script splits them into function blocks and
  retrieves the two most similar to each spec.
- Then: `py generate.py --regimes rag`

## 6. Send it back

Zip the whole `generated\` folder and upload it. Compilation and both verification regimes run on
the Linux side.

## What gets saved

For each (model, regime, spec): `S01.st` (the extracted code, never edit it) and `S01.json`
(prompt, untouched response, model version reported by the API, tokens, timestamp).
`generated\run_log.jsonl` has one line per call, including transport errors.

## Cost

About 2,500 tokens per call (prompt plus answer), so ~180 calls is roughly 450k tokens across all
four providers (more if reasoning models think at length). Check each provider's current price list; this is typically a few dollars in total.
