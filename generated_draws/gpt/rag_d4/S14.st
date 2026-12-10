FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    fill_valve : BOOL;
END_VAR

(* 40% = 409.2 counts; 60% = 613.8 counts. *)
IF level_raw <= 409 THEN
    fill_valve := TRUE;
ELSIF level_raw >= 614 THEN
    fill_valve := FALSE;
END_IF;
(* Otherwise, retain the previous valve state. *)

END_FUNCTION_BLOCK
