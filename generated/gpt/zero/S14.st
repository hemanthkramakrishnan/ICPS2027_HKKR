FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    fill_valve : BOOL;
END_VAR

IF level_raw <= 409 THEN
    (* Strictly below 40%: level_raw < 409.2 counts. *)
    fill_valve := TRUE;
ELSIF level_raw >= 614 THEN
    (* Strictly above 60%: level_raw > 613.8 counts. *)
    fill_valve := FALSE;
END_IF;
(* Otherwise, retain the previous valve state. *)

END_FUNCTION_BLOCK
