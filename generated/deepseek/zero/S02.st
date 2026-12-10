FUNCTION_BLOCK PumpDryRun
VAR_INPUT
    run_cmd : BOOL;
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    pump_run : BOOL;
END_VAR

IF run_cmd AND (INT_TO_REAL(level_raw) * 100.0 / 1023.0 > 10.0) THEN
    pump_run := TRUE;
ELSE
    pump_run := FALSE;
END_IF;

END_FUNCTION_BLOCK
