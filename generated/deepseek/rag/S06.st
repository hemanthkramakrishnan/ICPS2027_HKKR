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
    avg_level : REAL;
    diff_pct  : REAL;
END_VAR

avg_level := ((INT_TO_REAL(a_raw) + INT_TO_REAL(b_raw)) / 2.0) / 1023.0 * 100.0;
diff_pct := ABS(INT_TO_REAL(a_raw) - INT_TO_REAL(b_raw)) / 1023.0 * 100.0;

high_alarm := avg_level >= 90.0;
disagree_alarm := diff_pct > 5.0;

END_FUNCTION_BLOCK
