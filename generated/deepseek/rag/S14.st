FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR

(* 40% of 1023 = 409.2 -> open when level is below 40%: raw <= 409 *)
(* 60% of 1023 = 613.8 -> close when level is above 60%: raw >= 614 *)

IF level_raw < 410 THEN
    fill_valve := TRUE;
ELSIF level_raw > 613 THEN
    fill_valve := FALSE;
END_IF;

(* Between 40% and 60% (raw 410..613) the output keeps its previous state *)
END_FUNCTION_BLOCK
