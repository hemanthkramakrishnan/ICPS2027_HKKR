# Hardware runs

One generator, three platforms: every platform gets the same renamed programs and the same input files.

- `hwlib.py`: test vectors, predicted outputs (MATIEC C on a 32-bit host), POU splitting and renaming
- `make_twincat.py`: TwinCAT 3 package for a batch (`--bench` adds the bench questions)
- `read_twincat.py`: reads a finished batch over ADS (Windows, `pip install pyads`)
- `twincat/<batch>/`: POUs to import, vectors, predicted outputs, manifest, rename log, RUN_SHEET.md

Rule: generated code is never edited. The only change is the suffix `_<SID>_<model>_<regime>` on each
POU name it defines, logged in `rename_log.txt`.

Build a package (Linux side): `python3 hardware/make_twincat.py --batch pilot --bench --programs gpt/zero/S01 deepseek/one/S08`
