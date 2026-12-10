FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct : REAL;                  (* scaled level 0.0 .. 100.0 % *)
END_VAR
VAR CONSTANT
  RAW_MIN  : INT  := 0;
  RAW_MAX  : INT  := 1023;
  PCT_LOW  : REAL := 40.0;           (* open below this level *)
  PCT_HIGH : REAL := 60.0;           (* close above this level *)
END_VAR

  (* Signal plausibility: a raw value outside the transmitter span means
     a wiring or transmitter fault. Fail safe by closing the fill valve
     so the tank cannot overflow on a bad measurement. *)
  IF (level_raw < RAW_MIN) OR (level_raw > RAW_MAX) THEN
    fill_valve := FALSE;
  ELSE
    (* Linear scaling from raw counts to percent *)
    level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
                 / INT_TO_REAL(RAW_MAX - RAW_MIN);

    (* Two-point hysteresis control *)
    IF level_pct < PCT_LOW THEN
      fill_valve := TRUE;            (* level low  -> open valve *)
    ELSIF level_pct > PCT_HIGH THEN
      fill_valve := FALSE;           (* level high -> close valve *)
    END_IF;
    (* Between 40 % and 60 %: fill_valve keeps its previous state.
       It is a VAR_OUTPUT of the FB instance, so it holds its value
       between calls. *)
  END_IF;

END_FUNCTION_BLOCK
