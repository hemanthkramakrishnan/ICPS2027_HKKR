FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  LEVEL_LOW  : REAL := 40.0;   (* % - open below this *)
  LEVEL_HIGH : REAL := 60.0;   (* % - close above this *)
END_VAR
VAR
  level_pct   : REAL;           (* scaled level 0..100 % *)
  valve_state : BOOL := FALSE;  (* latched valve command (retained between scans) *)
  raw_fault   : BOOL;           (* raw signal outside valid span *)
END_VAR

(*
  FV-114 / T-114 level control with hysteresis.
  Called once per scan (100 ms).
  - level < 40 %  -> open fill valve
  - level > 60 %  -> close fill valve
  - 40..60 %      -> hold previous state
  Out-of-range raw signal (transmitter fault) -> valve forced closed
  (fail-safe against overfilling).
*)

raw_fault := (level_raw < RAW_MIN) OR (level_raw > RAW_MAX);

IF raw_fault THEN
  valve_state := FALSE;
ELSE
  (* linear scaling 0..1023 counts -> 0..100 % *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0 / INT_TO_REAL(RAW_MAX - RAW_MIN);

  IF level_pct < LEVEL_LOW THEN
    valve_state := TRUE;
  ELSIF level_pct > LEVEL_HIGH THEN
    valve_state := FALSE;
  END_IF;
  (* between LEVEL_LOW and LEVEL_HIGH: keep previous state *)
END_IF;

fill_valve := valve_state;

END_FUNCTION_BLOCK
