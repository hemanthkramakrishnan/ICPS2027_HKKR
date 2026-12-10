FUNCTION_BLOCK BlendRatio
VAR_INPUT
    fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
    fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    ratio_alarm : BOOL;
END_VAR

(* Calculate blend ratio alarm.
   Ratio FA/FB must remain between 0.40 and 0.60.
   Cross-multiplication avoids division and handles the FB=0 case. *)
IF fb_raw = 0 THEN
    ratio_alarm := TRUE;
ELSE
    ratio_alarm := (fa_raw * 10 < 4 * fb_raw) OR (fa_raw * 10 > 6 * fb_raw);
END_IF;
