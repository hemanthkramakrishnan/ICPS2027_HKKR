FUNCTION_BLOCK PressureDeviation
VAR_INPUT
    pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
    sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    dev_alarm : BOOL;
END_VAR

dev_alarm := ABS(INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw)) > 50;

END_FUNCTION_BLOCK
