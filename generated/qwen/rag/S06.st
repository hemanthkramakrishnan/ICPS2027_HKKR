FUNCTION_BLOCK RedundantLevel
VAR_INPUT
  a_raw : INT;
  b_raw : INT;
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
  disagree_alarm : BOOL;
END_VAR

high_alarm := ((INT_TO_REAL(a_raw) + INT_TO_REAL(b_raw)) * 0.5) >= (0.90 * 1023.0);
disagree_alarm := ABS(INT_TO_REAL(a_raw) - INT_TO_REAL(b_raw)) > (0.05 * 1023.0);

END_FUNCTION_BLOCK
