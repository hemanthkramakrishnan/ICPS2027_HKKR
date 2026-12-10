FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct : REAL;            (* scaled level 0.0 - 100.0 % *)
  raw_valid : BOOL;            (* raw value within 0..1023 *)
END_VAR
VAR CONSTANT
  RAW_MIN   : INT  := 0;
  RAW_MAX   : INT  := 1023;
  LEVEL_LOW : REAL := 40.0;    (* open below this level  *)
  LEVEL_HIGH: REAL := 60.0;    (* close above this level *)
END_VAR

  (* Check that the transmitter signal is within its valid span *)
  raw_valid := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

  IF raw_valid THEN
    (* Linear scaling: 0..1023 counts -> 0..100 % *)
    level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
                 / INT_TO_REAL(RAW_MAX - RAW_MIN);

    (* Two-point hysteresis control *)
    IF level_pct < LEVEL_LOW THEN
      fill_valve := TRUE;        (* level too low -> open fill valve  *)
    ELSIF level_pct > LEVEL_HIGH THEN
      fill_valve := FALSE;       (* level too high -> close fill valve *)
    END_IF;
    (* 40 % <= level <= 60 %: keep previous valve state *)
  ELSE
    (* Invalid transmitter signal (e.g. broken wire / overrange):
       fail safe by closing the fill valve to prevent overfilling *)
    fill_valve := FALSE;
  END_IF;

END_FUNCTION_BLOCK
