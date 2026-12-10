FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR

(* 10% of 0-1023 span is 102.3 counts, so level must be at least 103 counts *)
pump_run := run_cmd AND (level_raw > 102);

END_FUNCTION_BLOCK
