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
    a_percent : REAL;
    b_percent : REAL;
    average_percent : REAL;
END_VAR

a_percent := INT_TO_REAL(a_raw) * 100.0 / 1023.0;
b_percent := INT_TO_REAL(b_raw) * 100.0 / 1023.0;
average_percent := (a_percent + b_percent) * 0.5;

high_alarm := average_percent >= 90.0;
disagree_alarm := ABS(a_percent - b_percent) > 5.0;

END_FUNCTION_BLOCK
