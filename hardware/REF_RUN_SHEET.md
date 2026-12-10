# Run sheet: human reference programs (RO4) on the four platforms

One batch, called `ref`, holds 16 programs: your 15 current files (`human/ref/S01` … `S15`) plus the
first-declared S01 (`human/v1/S01`, from commit 8f3dbc5), so both S01 versions have hardware results.
They get exactly the same treatment as the AI programs: same test inputs (sweeps, random sequences, and
the verifier's counterexamples), same runner, a block-name suffix as the only change (`rename_log.txt`).

About 13,300 scans in total: **about 22 minutes** of PLC time on TwinCAT, the Pi and the P2CDS-622
(100 ms per scan), and about 4 minutes on the Uno. Do the four in any order. Start with `git pull`.

If one of your blocks does not compile on a platform, **do not fix it**: copy the error lines into
`results\hw\<platform>\ref_compile_errors.txt`, exclude that block and its runner `P_<same name>` from
the build, delete its line in `MAIN_ref`, and carry on. A compile difference between platforms is a result.

## 1. TwinCAT 3 (PC)

1. In the PLC project: right-click **POUs** > Add > Existing Item, select every file in
   `plc-hw-gap\hardware\twincat\ref\POUs\`.
2. In the default **MAIN**, change the one line to `MAIN_ref();`.
3. Build > Build Solution. Activate Configuration, Login (accept the download), Start.
4. Wait until `MAIN_ref.bAllDone` is TRUE (about 22 min).
5. In `plc-hw-gap\hardware\`: `py read_twincat.py --batch ref`
6. Commit `results\hw\twincat_pc\ref\` and push.

## 2. Raspberry Pi (CODESYS, OPC UA)

1. Open the Pi project in CODESYS. **Tools > Scripting > Execute Script File...** >
   `hardware\codesys\import_hwgap.py`. It reports 16 + 1 new POUs created (the human blocks, their
   runners and `MAIN_ref`) and the rest updated, unchanged.
2. Build (F11). In **Symbol Configuration**, tick the new `P_S??_human_*` runners and `MAIN_ref`
   (as you did for the other batches), then Build again.
3. Login (accept the download), Start.
4. In `plc-hw-gap\hardware\`:
   `py read_codesys.py --host 192.168.1.219 --user pi --password <your password> --secure --start ref`
5. After about 22 min:
   `py read_codesys.py --host 192.168.1.219 --user pi --password <your password> --secure --batch ref`
6. Commit `results\hw\codesys_pi\ref\` and push.

## 3. AutomationDirect P2CDS-622 (CODESYS, read through the IDE)

1. Open the P2CDS project. **Tools > Scripting > Execute Script File...** > `hardware\codesys\import_hwgap.py`.
2. Build (F11). Login (accept the download), Start.
3. In `PLC_PRG` online, set `nBatch` to **6** (= ref) and write it (Ctrl+F7).
4. After about 22 min, check `MAIN_ref.bAllDone` is TRUE. Stay logged in and run
   **Tools > Scripting > Execute Script File...** > `hardware\codesys\read_in_ide.py`.
   It skips the batches already read and reads only `ref`.
5. `py score_csvs.py --platform codesys_p2cds --batch ref`
6. Commit `results\hw\codesys_p2cds\ref\` and push.

## 4. Arduino Uno

1. Open `plc-hw-gap\hardware\uno\ref\hwgap_ref\hwgap_ref.ino`, board Arduino Uno, your port, **Upload**
   (about 13 KB).
2. Close the Serial Monitor. `py read_uno.py --port COM3 --batch ref` (about 4 minutes).
3. Commit `results\hw\arduino_uno\ref\` and push.

Checked before shipping: the Uno sketch was built with the IDE's flags and driven over its serial
protocol in a simulator; all 13,339 replies equal the 16-bit prediction. The TwinCAT, CODESYS and Uno
packages use byte-identical input files.

When the four are pushed, tell me and I will score them and add the human-versus-AI comparison.
