FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_percent : REAL;
END_VAR

level_percent := INT_TO_REAL(level_raw) * 100.0 / 1023.0;

IF level_percent < 40.0 THEN
  fill_valve := TRUE;
ELSIF level_percent > 60.0 THEN
  fill_valve := FALSE;
END_IF;

END_FUNCTION_BLOCK
