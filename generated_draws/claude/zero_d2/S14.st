FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct   : REAL;             (* scaled level in percent *)
  valve_state : BOOL := FALSE;    (* latched valve state, starts closed *)
END_VAR
VAR CONSTANT
  RAW_MIN   : INT  := 0;
  RAW_MAX   : INT  := 1023;
  LOW_LIMIT : REAL := 40.0;       (* open below this level, % *)
  HIGH_LIMIT: REAL := 60.0;       (* close above this level, % *)
END_VAR

(* Signal validity check: an out-of-range raw value indicates a
   transmitter/wiring fault. Fail safe by closing the fill valve
   to prevent overfilling the tank on a bad measurement. *)
IF (level_raw < RAW_MIN) OR (level_raw > RAW_MAX) THEN
  valve_state := FALSE;
ELSE
  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);

  (* Hysteresis control *)
  IF level_pct < LOW_LIMIT THEN
    valve_state := TRUE;          (* level low: open fill valve *)
  ELSIF level_pct > HIGH_LIMIT THEN
    valve_state := FALSE;         (* level high: close fill valve *)
  END_IF;
  (* 40 % <= level <= 60 %: keep previous state *)
END_IF;

fill_valve := valve_state;

END_FUNCTION_BLOCK
