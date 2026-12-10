FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR

(* 40% of 1023 = 409.2 counts; 60% of 1023 = 613.8 counts *)
IF level_raw <= 409 THEN
  fill_valve := TRUE;
ELSIF level_raw >= 614 THEN
  fill_valve := FALSE;
ELSE
  fill_valve := fill_valve;
END_IF;

END_FUNCTION_BLOCK
