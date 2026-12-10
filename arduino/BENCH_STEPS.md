# Arduino bench run: S01 tank alarm (about 45 minutes)

## 1. Wire it (5 min)
- Potentiometer: one outer leg to **5V**, the other outer leg to **GND**, middle leg to **A0**.
- Optional second LED: pin **12** -> 220 ohm resistor -> LED long leg; LED short leg -> **GND**.
- The board's built-in LED (pin 13, marked "L") is the INT alarm. Pin 12 is the DINT alarm.

## 2. Upload (5 min)
- Arduino IDE -> File -> Open -> `tank_alarm/tank_alarm.ino` (keep `alarm_logic.h` in the same folder).
- Tools -> Board -> **Arduino Uno**. Tools -> Port -> your board.
- Upload. Open Tools -> Serial Monitor, set **115200 baud**, line ending "Newline".

## 3. Self-test on silicon (5 min)  -> this is the result
- Type `S`, press Enter. 1024 rows scroll past, ending with `# self-test done`.
- Select all in the Serial Monitor, copy, paste into a file `board_selftest.txt`.
- Run: `python3 compare.py board_selftest.txt uno`
- Expected (from the verifier and the simulator): 205 MATCH-UNSAFE, 819 MATCH-SAFE,
  0 disagreements, INT alarm silent for 819-1023, DINT wrong 0.
  **If your board shows anything else, that is a finding. Do not "fix" it; write it down.**

## 4. Live demo with the real ADC (10 min)  -> this is the demo
- It is already in live mode after the self-test.
- Turn the knob slowly from one end to the other.
- Watch: the pin-12 LED (DINT) comes on at about 80% of the turn and stays on.
  The built-in LED (INT) **never** comes on. The tank is full and the alarm is dead.
- Record a 20-30 second phone video of this. That clip is your progress update.
- Copy the LIVE rows into `board_live.txt` and run `python3 compare.py board_live.txt uno_live`.

## 5. Record it (5 min)
- Note: board (genuine/clone), IDE version, date, anything odd.
- Add both CSVs and the video filename to `results/hw/`.
