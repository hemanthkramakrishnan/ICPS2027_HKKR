FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR

(*
  0 counts    = 0%
  1023 counts = 100%

  40% = 409.2 counts, so integer counts <= 409 are below 40%.
  60% = 613.8 counts, so integer counts >= 614 are above 60%.

  In the deadband, fill_valve is left unchanged.
*)
IF level_raw <= 409 THEN
  fill_valve := TRUE;
ELSIF level_raw >= 614 THEN
  fill_valve := FALSE;
END_IF;

END_FUNCTION_BLOCK
