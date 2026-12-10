(* S14 - Level control with hysteresis
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Fill valve FV-114 keeps tank T-114 between 40% and 60%. The level transmitter reports raw
   counts 0 to 1023 for 0 to 100%. Open the valve when the level falls below 40%. Close it when
   the level rises above 60%. Between 40% and 60%, keep the valve in its previous state.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-03    Time taken: 5 min
*)
FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR CONSTANT
  raw_min    : INT  := 0;
  raw_max    : INT  := 1023;
  low_thresh : REAL := 40.0;
  high_thresh: REAL := 60.0;
END_VAR
VAR
  level_pct  : REAL;
END_VAR

level_pct := (INT_TO_REAL(level_raw - raw_min) / INT_TO_REAL(raw_max - raw_min)) * 100.0;

IF level_pct < low_thresh THEN
  fill_valve := TRUE;
ELSIF level_pct > high_thresh THEN
  fill_valve := FALSE;
END_IF;

END_FUNCTION_BLOCK
