# CODESYS run sheet: Raspberry Pi 3 B+ (later the AutomationDirect P2CDS-622)

Nothing is copied onto the Pi by hand. Everything goes through the CODESYS project on your PC:

| File (in `plc-hw-gap\hardware\`) | What it does | Where it runs |
|---|---|---|
| `codesys\import_hwgap.py` | Creates all 65 generated blocks, their test runners, the batch programs and `P_Bench` in your project | Inside CODESYS (a script) |
| `read_codesys.py` | Starts a batch and reads the results back over OPC UA | Your PC, in a command window |
| `codesys\<batch>\` | Inputs, predicted outputs and the program list for each batch | Read by `read_codesys.py` |

One project holds all 65 programs. `PLC_PRG.nBatch` chooses what runs: 0 = idle, 1 = pilot,
2 = b1, 3 = b2, 4 = b3, 5 = b4. You download once and then start batches from the PC.

## Once

1. `git pull`. Then: `py -m pip install asyncua`
2. The project you created: device **CODESYS Control for Raspberry Pi SL**, PLC_PRG in **ST**.
3. **Tools > Scripting > Execute Script File...** and pick `hardware\codesys\import_hwgap.py`.
   It prints how many POUs it created (137, counting PLC_PRG, which it updates). It also tries
   to set the task to 100 ms and add the Symbol Configuration; it says if either needs doing by hand.
   (No Scripting menu? Tell me; it is an add-on in some installs.)
4. **Task Configuration > MainTask**: Cyclic, interval **t#100ms**. Check this even if the script set it.
5. **Build > Build (F11)**.
   - **If a generated block does not compile, do not fix it.** Copy the error lines into
     `results\hw\codesys_pi\compile_errors.txt` with the block's name. Then delete that block and its
     runner `P_<same name>`, and delete that runner's line in its `MAIN_bN`. Build again.
     A program that MATIEC and TwinCAT compiled but CODESYS rejects is a result.
6. **Symbol Configuration** (under Application; if missing: right-click Application > Add Object >
   Symbol Configuration, tick **Support OPC UA features**). Open it, click **Build** in its toolbar,
   and make sure these are ticked: `PLC_PRG`, `P_Bench`, every `MAIN_...` and every `P_...`.
   Ticking the program's own box ticks all its variables. Build again (F11).
7. **Online > Login** (Alt+F8) to the Pi, accept the download, then **Debug > Start** (F5).
8. Check the connection from a command window in `plc-hw-gap\hardware\`:
   `py read_codesys.py --host plcpi.local --check`
   - Login error: add `--user <name> --password <pw>` (the device user you created).
   - `--endpoints` shows only "None" with no logins: the Pi's OPC UA server has no certificate yet.
     In CODESYS: **View > Security Screen > Devices** tab, select the Pi, select **OPC UA Server**
     in its own certificates, click **create certificate**, then restart the runtime
     (deploy tool > Operation, or reboot the Pi). After that, always add `--secure`.
   - With `--secure`, the Pi may quarantine the reader's certificate on the first try: trust it in
     the same Security Screen (the Pi's untrusted/quarantined certificates) and run again.
   - Send me the message if neither works.

## Runs (about 2 minutes, then 4 x 25 minutes)

9. Bench: `py read_codesys.py --host plcpi.local --bench`
10. Pilot: `--start pilot`, wait 2 minutes, then `--batch pilot`.
11. For b1 to b4: `--start bN`, wait 25 minutes, then `--batch bN`. Paste each console output to me.
    - Starting the next batch needs nothing else. Running the **same** batch again needs
      **Online > Reset Cold**, Start, then `--start` again.
12. Divide by zero, last because it may stop the PLC:
    `--arm q3a`, then screenshot the Pi's **Log** tab (double-click Device > Log).
    Then Online > Reset Cold, Start, and `--arm q3b`, screenshot again.
13. Commit `results\hw\codesys_pi\`.

## The 2-hour demo licence

Without a licence the runtime stops after 2 hours. A batch is 25 minutes, so this only matters
if it stops mid-batch: restart the runtime (deploy tool > Operation > Start, or reboot the Pi),
Login, Reset Cold, Start, and `--start` that batch again.

## Later: the P2CDS-622

Same project and files. Change the device (right-click Device > Update Device > the P2CDS),
build, download, and add `--platform codesys_p2cds` and its IP address to every `read_codesys.py` call.

## P2CDS-622: read through the CODESYS IDE instead of OPC UA

The P2CDS-622 runtime does not implement the IecVarAccess component (Library Manager:
`CmpIecVarAccess Implementation = NotImplementedByDevice`), so a Symbol Configuration cannot build
and OPC UA cannot publish the variables. Results are read through the IDE's own online connection.

1. In the P2CDS project: delete the **Symbol Configuration** and the libraries you added for it
   (CmpIecVarAccess, IecVarAccess, IecVarAccess3 Interfaces). Build: 0 errors.
2. Login, download, Start. Do not download again or Reset until the results are read:
   all five batches stay in the PLC's memory until then.
3. Start each batch from the IDE: in `PLC_PRG` online, set `nBatch` (1 = pilot, 2 = b1, 3 = b2,
   4 = b3, 5 = b4) in the Prepared value column, then Ctrl+F7 (write). When `MAIN_<batch>.bAllDone`
   is TRUE, start the next one. Pilot about 2 minutes, each b about 25 minutes.
4. When all five are done, while still logged in: **Tools > Scripting > Execute Script File** >
   `hardware\codesys\read_in_ide.py`. It reads about 65,000 values; it prints progress per program.
5. `py score_csvs.py --platform codesys_p2cds`, then commit `results\hw\codesys_p2cds\`.
6. Divide-by-zero last, as before (set `P_Bench.q3a_armed` TRUE, screenshot the log; Reset Cold; then q3b).
