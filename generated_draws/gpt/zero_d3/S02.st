FUNCTION_BLOCK PumpDryRun
VAR_INPUT
    run_cmd : BOOL;
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    pump_run : BOOL;
END_VAR

pump_run := run_cmd AND ((INT_TO_REAL(level_raw) * 100.0 / 1023.0) > 10.0);

END_FUNCTION_BLOCK
