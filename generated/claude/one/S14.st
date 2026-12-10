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
  LOW_LIMIT  : REAL := 40.0;   (* % - open valve below this *)
  HIGH_LIMIT : REAL := 60.0;   (* % - close valve above this *)
END_VAR
VAR
  level_pct    : REAL;
  sensor_fault : BOOL;
END_VAR

  (* Signal validity check: a raw value outside the transmitter span is
     treated as a sensor fault. *)
  sensor_fault := (level_raw < RAW_MIN) OR (level_raw > RAW_MAX);

  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);

  IF sensor_fault THEN
    (* Fail-safe: stop filling on invalid level signal to avoid overfill *)
    fill_valve := FALSE;
  ELSIF level_pct < LOW_LIMIT THEN
    fill_valve := TRUE;            (* level too low -> open fill valve *)
  ELSIF level_pct > HIGH_LIMIT THEN
    fill_valve := FALSE;           (* level too high -> close fill valve *)
  END_IF;
  (* 40 % .. 60 % inclusive: no assignment, valve keeps previous state *)

END_FUNCTION_BLOCK
