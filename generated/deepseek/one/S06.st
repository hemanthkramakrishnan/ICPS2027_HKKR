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
    level_a : REAL;
    level_b : REAL;
    avg_level : REAL;
END_VAR

    level_a := INT_TO_REAL(a_raw) * 100.0 / 1023.0;
    level_b := INT_TO_REAL(b_raw) * 100.0 / 1023.0;
    avg_level := (level_a + level_b) / 2.0;

    high_alarm := avg_level >= 90.0;
    disagree_alarm := ABS(level_a - level_b) > 5.0;

END_FUNCTION_BLOCK
