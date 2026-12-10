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
  PCT_SPAN   : REAL := 100.0;
  LOW_LIMIT  : REAL := 40.0;   (* open fill valve below this level  *)
  HIGH_LIMIT : REAL := 60.0;   (* close fill valve above this level *)
END_VAR
VAR
  level_pct   : REAL;          (* scaled level 0-100 %              *)
  valve_state : BOOL := FALSE; (* latched valve command (memory)    *)
  sensor_ok   : BOOL;          (* raw signal within valid range     *)
END_VAR

(* ---------------------------------------------------------------
   Plausibility check of the raw transmitter signal.
   A value outside 0..1023 indicates a transmitter / wiring /
   I/O fault. In that case the fill valve is forced closed
   (fail-safe: prevent overfilling on an unknown level).
   --------------------------------------------------------------- *)
sensor_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

IF sensor_ok THEN
  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * PCT_SPAN
               / INT_TO_REAL(RAW_MAX - RAW_MIN);

  (* Two-point (hysteresis) control *)
  IF level_pct < LOW_LIMIT THEN
    valve_state := TRUE;           (* level low  -> open valve  *)
  ELSIF level_pct > HIGH_LIMIT THEN
    valve_state := FALSE;          (* level high -> close valve *)
  END_IF;
  (* 40 % <= level <= 60 %: keep previous state (no assignment) *)
ELSE
  level_pct   := 0.0;
  valve_state := FALSE;            (* fail-safe: close valve on sensor fault *)
END_IF;

fill_valve := valve_state;

END_FUNCTION_BLOCK
