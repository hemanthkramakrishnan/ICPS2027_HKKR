FUNCTION_BLOCK BlendRatio
VAR_INPUT
    fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
    fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    ratio_alarm : BOOL;
END_VAR

IF fb_raw = 0 THEN
    ratio_alarm := TRUE;
ELSE
    (* Exact comparison against inclusive limits 0.40 and 0.60. *)
    ratio_alarm :=
        (INT_TO_DINT(fa_raw) * DINT#5 < INT_TO_DINT(fb_raw) * DINT#2)
        OR
        (INT_TO_DINT(fa_raw) * DINT#5 > INT_TO_DINT(fb_raw) * DINT#3);
END_IF;

END_FUNCTION_BLOCK
