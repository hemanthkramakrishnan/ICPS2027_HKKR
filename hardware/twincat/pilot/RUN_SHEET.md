# TwinCAT pilot: run sheet (about 30 minutes)

What this proves: the import, the runner, the read-out and the comparison all work, on 2 programs,
and it answers the three bench questions for TwinCAT. Nothing here is edited by hand.

| File in `POUs\` | What it is |
|---|---|
| `TankHighAlarm_S01_gpt_zero` | GPT zero-shot S01, renamed only |
| `ValveOutput_S08_deepseek_one` | DeepSeek one-shot S08, renamed only (the Uno-only failure) |
| `P_S01_gpt_zero`, `P_S08_deepseek_one` | Runners: feed one input set per 100 ms cycle, store outputs |
| `P_Bench` | The three bench questions |
| `MAIN_pilot` | Calls `P_Bench` every cycle and the two runners one after the other |

## Steps

1. `git pull` so `plc-hw-gap\hardware\` is on your PC.
2. Open your TwinCAT XAE project. If you don't have one yet: File > New > Project > TwinCAT XAE Project,
   then right-click **PLC** > Add New Item > Standard PLC Project.
3. In the PLC project, right-click **POUs** > Add > Existing Item. Select all six `.TcPOU` files in
   `plc-hw-gap\hardware\twincat\pilot\POUs\`.
4. Open the default **MAIN** program and type one line in its body: `MAIN_pilot();`
5. SYSTEM > Tasks > **PlcTask**: set the cycle time to **100 ms** (one cycle = one scan in the specs).
6. Build > Build Solution. Expect 0 errors. Overflow warnings in `P_Bench` are fine: overflow is what it tests.
7. Click **Activate Configuration**. Say yes to Run mode, and generate the 7-day trial license if asked.
   - Real-time will not start (Hyper-V or Core isolation message)? Note it, and use the TwinCAT User Mode
     Runtime instead.
8. PLC > **Login** (accept the download), then **Start**.
9. Wait about 3 minutes. In the online view of `MAIN_pilot`, `bAllDone` turns TRUE.
10. In a command prompt in `plc-hw-gap\hardware\`:
    ```
    py -m pip install pyads
    py read_twincat.py --bench --batch pilot
    ```
    If it cannot connect, replace `127.0.0.1.1.1` with your PC's own AMS Net ID:
    `py read_twincat.py --bench --batch pilot --ams <your AMS Net ID>`.
11. **Divide by zero, last, in two parts.** Only after `bAllDone` is TRUE and step 10 is saved.
    - Q3a (REAL): in `P_Bench` online, set `q3a_armed` TRUE and write it (Ctrl+F7). Screenshot the
      Error List and the PLC state, then run `py read_twincat.py --bench`.
    - If the PLC stopped: PLC > Reset Cold, then Start. Then Q3b (integer): set `q3b_armed` TRUE, write,
      screenshot, `py read_twincat.py --bench` again.
12. Commit `results\hw\twincat_pc\` and paste the console output to me.

## What to expect

| Check | If TwinCAT does 32-bit math | If it did 16-bit math |
|---|---|---|
| `q1_div_store` | 100 | -31 |
| `q2_inc` | -32768 (wraps) or 32767 (saturates): this is the question | same |
| S01 outputs = prediction | 1024/1024 | 1024/1024 (S01 uses REAL) |
| S08 outputs = prediction | 250/250 | 157/250 |
| S08 at demand 93 | 3808 | -123 |

The predictions in `predicted\` assume 32-bit intermediate math. Anything else is a finding,
not a failure: send it as is.
