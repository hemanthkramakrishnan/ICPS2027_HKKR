FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR

  IF level_raw <= 409 THEN       (* Below 40%: raw < 409.2 *)
    fill_valve := TRUE;
  ELSIF level_raw >= 614 THEN    (* Above 60%: raw > 613.8 *)
    fill_valve := FALSE;
  END_IF;                       (* Otherwise retain previous state *)

END_FUNCTION_BLOCK
