FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  level_pct : REAL;
END_VAR

  level_pct := (INT_TO_REAL(level_raw) / 1023.0) * 100.0;
  high_alarm := level_pct >= 80.0;

END_FUNCTION_BLOCK
