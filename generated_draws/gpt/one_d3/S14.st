FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct : REAL;
END_VAR

level_pct := INT_TO_REAL(level_raw) * 100.0 / 1023.0;

IF level_pct < 40.0 THEN
  fill_valve := TRUE;
ELSIF level_pct > 60.0 THEN
  fill_valve := FALSE;
END_IF;
(* Otherwise retain the previous valve state. *)

END_FUNCTION_BLOCK
