# TwinCAT full run: batches b1 to b4 (about 25 minutes of PLC time each)

The pilot proved the chain. These four batches hold the other 63 programs of the hardware subset
(`batches.json` lists which). Same project, same steps, one batch at a time.

## For each batch (bN = b1, b2, b3, b4)

1. `git pull`.
2. In the PLC project: right-click **POUs** > Add > Existing Item, and select every file in
   `plc-hw-gap\hardware\twincat\bN\POUs\`.
3. In the default **MAIN**, change the one line to `MAIN_bN();` (for example `MAIN_b1();`).
4. Build > Build Solution.
   - **If a generated block does not compile, do not fix it.** Copy the error lines into
     `results\hw\twincat_pc\twincat_compile_errors.txt` (with the block's name). Then:
     right-click that block and its runner `P_<same name>` > Exclude from Build, and delete that
     runner's one line in `MAIN_bN`. Build again. A program that compiles with MATIEC but not with
     TwinCAT is a result.
5. Activate Configuration (if asked), Login (accept the download), Start.
6. Wait until `bAllDone` in `MAIN_bN` is TRUE, about 25 minutes. You can leave it.
7. In `plc-hw-gap\hardware\`: `py read_twincat.py --batch bN`
8. Commit `results\hw\twincat_pc\` (and the error file, if any). Paste the console output to me.

Each line of the output should read `inputs as sent: yes`. The `outputs = 32-bit prediction`
count is the headline: for most programs it should be every scan. Any program below that is
exactly what the study is looking for, so send it as it is.

## Divide by zero (still to do from the pilot)

Any time the PLC is running, before or after a batch:
- In `P_Bench` online, set `q3a_armed` TRUE, write (Ctrl+F7). Screenshot the Error List.
  `py read_twincat.py --bench`.
- If the PLC stopped: PLC > Reset Cold, Start. Then the same with `q3b_armed`.
