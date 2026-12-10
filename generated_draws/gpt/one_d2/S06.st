FUNCTION_BLOCK RedundantLevel
VAR_INPUT
  a_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  b_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
  disagree_alarm : BOOL;
END_VAR
VAR
  a_pct : REAL;
  b_pct : REAL;
  average_pct : REAL;
END_VAR

a_pct := INT_TO_REAL(a_raw) * 100.0 / 1023.0;
b_pct := INT_TO_REAL(b_raw) * 100.0 / 1023.0;
average_pct := (a_pct + b_pct) / 2.0;

high_alarm := average_pct >= 90.0;
disagree_alarm := ABS(a_pct - b_pct) > 5.0;

END_FUNCTION_BLOCK
