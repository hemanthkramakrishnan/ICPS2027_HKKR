FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  raw_clamped : INT;
  level_pct   : REAL;
  valve_state : BOOL := FALSE;   (* remembered valve state between scans *)
END_VAR
VAR CONSTANT
  RAW_MIN   : INT  := 0;
  RAW_MAX   : INT  := 1023;
  LOW_LIMIT : REAL := 40.0;      (* open below this level *)
  HIGH_LIMIT: REAL := 60.0;      (* close above this level *)
END_VAR

(* limit raw value to transmitter span *)
raw_clamped := LIMIT(RAW_MIN, level_raw, RAW_MAX);

(* scale raw counts 0..1023 to 0..100 % *)
level_pct := INT_TO_REAL(raw_clamped - RAW_MIN) * 100.0
             / INT_TO_REAL(RAW_MAX - RAW_MIN);

(* hysteresis control *)
IF level_pct < LOW_LIMIT THEN
  valve_state := TRUE;           (* level low: open fill valve *)
ELSIF level_pct > HIGH_LIMIT THEN
  valve_state := FALSE;          (* level high: close fill valve *)
END_IF;
(* between 40 % and 60 %: keep previous state *)

fill_valve := valve_state;

END_FUNCTION_BLOCK
