FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct   : REAL;          (* scaled level in percent *)
  valve_state : BOOL := FALSE; (* latched valve command, retained between scans *)
  sensor_fault: BOOL := FALSE; (* raw signal outside valid span *)
END_VAR
VAR CONSTANT
  RAW_MIN  : INT  := 0;
  RAW_MAX  : INT  := 1023;
  LOW_SP   : REAL := 40.0;     (* open below this level *)
  HIGH_SP  : REAL := 60.0;     (* close above this level *)
END_VAR

(* Validate the raw signal: out-of-span counts are treated as a transmitter fault *)
sensor_fault := (level_raw < RAW_MIN) OR (level_raw > RAW_MAX);

IF sensor_fault THEN
  (* Fail safe: close the fill valve to avoid overfilling on a bad reading *)
  valve_state := FALSE;
  level_pct := 0.0;
ELSE
  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0 / INT_TO_REAL(RAW_MAX - RAW_MIN);

  (* Hysteresis control *)
  IF level_pct < LOW_SP THEN
    valve_state := TRUE;          (* level low -> open fill valve *)
  ELSIF level_pct > HIGH_SP THEN
    valve_state := FALSE;         (* level high -> close fill valve *)
  END_IF;
  (* Between 40 % and 60 % (inclusive): keep previous state *)
END_IF;

fill_valve := valve_state;

END_FUNCTION_BLOCK
