FUNCTION_BLOCK RedundantLevel
VAR_INPUT
  a_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  b_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
  disagree_alarm : BOOL;
END_VAR

high_alarm :=
    ((INT_TO_REAL(a_raw) + INT_TO_REAL(b_raw)) * 50.0 / 1023.0) >= 90.0;

disagree_alarm :=
    (ABS(INT_TO_REAL(a_raw) - INT_TO_REAL(b_raw)) * 100.0 / 1023.0) > 5.0;

END_FUNCTION_BLOCK
