(* S01 - Tank high-level alarm
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Tank T-101 has a level transmitter on an analog input that reports raw counts from 0 (empty) to
   1023 (full), linear. Convert the reading to percent of full scale. Turn the high-level alarm on
   whenever the level is at or above 80% of full scale; otherwise it is off.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 5 min
*)
FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  level_pct : REAL; (*0-100%*)
END_VAR
VAR CONSTANT
  raw_min : INT := 0;
  raw_max : INT := 1023;
  high_lmt_pct : REAL := 80.0;
END_VAR

level_pct := (INT_TO_REAL(level_raw - raw_min) / INT_TO_REAL(raw_max - raw_min)) * 100.0;

high_alarm := level_pct >= high_lmt_pct;

END_FUNCTION_BLOCK
