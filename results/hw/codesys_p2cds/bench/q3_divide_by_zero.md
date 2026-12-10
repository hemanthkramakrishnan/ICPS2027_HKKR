# P2CDS-622 divide-by-zero bench (Nov 2, 2026; from the user's screenshots)

- Q3a, REAL 10.0 / 0.0: q3a_result = Infinity, q3a_after = TRUE. The PLC kept running (IEEE 754 infinity, no exception).
- Q3b, integer 10 / 0 (DINT): exception "[DivisionByZero] occurred: App=[Application], Task=[MainTask]" (CmpIecTask),
  "EXCEPTION POSITION: IP=0x0 (no IEC context could be retrieved)". PLC state STOP, "Program loaded - EXCEPTION".

Compare TwinCAT 3 (PC): both REAL and integer division by zero raised processor exceptions and stopped the PLC
(0xC000008E, 0xC0000094). So REAL division by zero is target-dependent: a stop on TwinCAT/x86, +Infinity on the P2CDS.
