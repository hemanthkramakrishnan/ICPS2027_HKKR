FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    level_percent : REAL;
END_VAR

level_percent := INT_TO_REAL(level_raw) * 100.0 / 1023.0;
high_alarm := level_percent >= 80.0;

END_FUNCTION_BLOCK
