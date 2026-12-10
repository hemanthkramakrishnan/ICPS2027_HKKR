FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct : REAL;             (* scaled level in percent *)
END_VAR
VAR CONSTANT
  RAW_MIN   : INT  := 0;
  RAW_MAX   : INT  := 1023;
  LOW_LIMIT  : REAL := 40.0;    (* open below this level *)
  HIGH_LIMIT : REAL := 60.0;    (* close above this level *)
END_VAR

(* Transmitter signal plausibility check.
   A raw value outside 0..1023 indicates a transmitter/wiring fault.
   Fail-safe: close the fill valve to avoid overfilling on a bad reading. *)
IF (level_raw < RAW_MIN) OR (level_raw > RAW_MAX) THEN
  fill_valve := FALSE;
ELSE
  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);

  (* Hysteresis control *)
  IF level_pct < LOW_LIMIT THEN
    fill_valve := TRUE;           (* level low: open valve *)
  ELSIF level_pct > HIGH_LIMIT THEN
    fill_valve := FALSE;          (* level high: close valve *)
  END_IF;
  (* 40 % <= level <= 60 %: fill_valve keeps its previous state *)
END_IF;

END_FUNCTION_BLOCK
