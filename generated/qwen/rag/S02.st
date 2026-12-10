FUNCTION_BLOCK PumpDryRun
VAR_INPUT
    run_cmd : BOOL;
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    pump_run : BOOL;
END_VAR

(*
  0 to 1023 counts represents 0 to 100%.
  10% of span = 102.3 counts.
  Therefore an integer count greater than 102 is above 10%.
*)
pump_run := run_cmd AND (level_raw > 102);

END_FUNCTION_BLOCK
