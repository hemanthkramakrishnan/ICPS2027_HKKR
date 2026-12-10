FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT; (* raw counts 0-1023, linear over 0-100% span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR

(* 10% level corresponds to 102.3 raw counts. Since level_raw is integer, raw > 102 means level is above 10%. *)
pump_run := run_cmd AND (level_raw > 102);

END_FUNCTION_BLOCK
