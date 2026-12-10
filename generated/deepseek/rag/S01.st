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

(* Convert raw counts to percent of full scale *)
level_pct := INT_TO_REAL(level_raw) * 100.0 / 1023.0;

(* High level alarm on at or above 80% *)
high_alarm := level_pct >= 80.0;

END_FUNCTION_BLOCK
