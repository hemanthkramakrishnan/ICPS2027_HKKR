FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct   : REAL;            (* scaled level in percent *)
  signal_ok   : BOOL;            (* raw value inside valid range *)
END_VAR
VAR CONSTANT
  RAW_MIN     : INT  := 0;
  RAW_MAX     : INT  := 1023;
  LOW_LIMIT   : REAL := 40.0;    (* open valve below this level *)
  HIGH_LIMIT  : REAL := 60.0;    (* close valve above this level *)
END_VAR

  (* Validate transmitter signal *)
  signal_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

  IF signal_ok THEN
    (* Linear scaling: 0..1023 counts -> 0..100 % *)
    level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
                 / INT_TO_REAL(RAW_MAX - RAW_MIN);

    (* Two-point hysteresis control *)
    IF level_pct < LOW_LIMIT THEN
      fill_valve := TRUE;            (* level low -> open fill valve *)
    ELSIF level_pct > HIGH_LIMIT THEN
      fill_valve := FALSE;           (* level high -> close fill valve *)
    END_IF;
    (* 40 % .. 60 %: fill_valve keeps its previous state *)
  ELSE
    (* Invalid transmitter signal: fail safe, close valve to prevent overfill *)
    fill_valve := FALSE;
  END_IF;

END_FUNCTION_BLOCK
