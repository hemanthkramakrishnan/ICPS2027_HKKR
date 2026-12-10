FUNCTION_BLOCK BlendRatio
VAR_INPUT
    fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
    fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    ratio_alarm : BOOL;
END_VAR

(* Cross-multiplication checks the inclusive band without division.
   DINT arithmetic prevents overflow; zero denominator always alarms. *)
ratio_alarm := (fb_raw = 0)
    OR (DINT#5 * INT_TO_DINT(fa_raw) < DINT#2 * INT_TO_DINT(fb_raw))
    OR (DINT#5 * INT_TO_DINT(fa_raw) > DINT#3 * INT_TO_DINT(fb_raw));

END_FUNCTION_BLOCK
