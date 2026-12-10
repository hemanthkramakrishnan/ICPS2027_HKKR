# Arduino Uno run: all 65 programs, one upload (about 10 minutes)

The Uno runs the exact C code the verifier checked (MATIEC output), compiled for its 8-bit chip,
where intermediate integer math is 16 bits. The PC streams each scan's inputs over USB and the board
answers with the outputs. Before shipping, this sketch was built with the same Arduino core and flags as
the IDE and driven over its serial port in the AVR simulator: 61,443 of 61,443 scans as predicted.

## Steps

1. `git pull`.
2. Plug in the Uno. Open `plc-hw-gap\hardware\uno\uall\hwgap_uall\hwgap_uall.ino` in the Arduino IDE.
3. Tools > Board > **Arduino Uno**; Tools > Port > the Uno's COM port. Note the port name (e.g. COM5).
4. Click **Upload**. It should report about 26 KB of 32 KB program storage used.
5. Close the Serial Monitor if it is open (only one program can use the port).
6. In a command prompt in `plc-hw-gap\hardware\`:
   ```
   py -m pip install pyserial
   py read_uno.py --port COM5 --batch uall
   ```
   (use your port). It prints one line per program as it goes; the whole run takes about 5-10 minutes.
7. Commit `results\hw\arduino_uno\` and paste the console output to me.

## What to expect

Every program should read `outputs = 16-bit prediction: N/N`. One program behaves differently from
TwinCAT, as predicted: `S08_deepseek_one`, whose valve output overflows in 16-bit math (93% demand
gives -123 instead of 3808). Any other difference is a finding; send it as it is.

## Extension (Nov 2): the other 100 "safe everywhere" programs, two uploads (x1, x2)

Added after the Part 3 feedback: the 20 random safe programs bound the verifier's miss rate only to
about 17% (95%). These two sketches hold the remaining 100 of the 120 programs every configuration
called safe, so the whole safe stratum is tested. Both were built with the IDE's core and flags and
driven in the AVR simulator before shipping: 40,781/40,781 and 39,372/39,372 scans as predicted.

1. `git pull`. Open `plc-hw-gap\hardware\uno\x1\hwgap_x1\hwgap_x1.ino`, board Arduino Uno, your port, **Upload** (about 17 KB).
2. Close the Serial Monitor. `py read_uno.py --port COM3 --batch x1` (about 10 minutes).
3. Open `uno\x2\hwgap_x2\hwgap_x2.ino`, **Upload** (about 19 KB), then `py read_uno.py --port COM3 --batch x2`.
4. Commit `results\hw\arduino_uno\x1` and `x2`, push, and paste the two last lines to me.
