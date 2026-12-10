FUNCTION_BLOCK BlendRatio
VAR_INPUT
    fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
    fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    ratio_alarm : BOOL;
END_VAR
VAR
    fa : DINT;
    fb : DINT;
END_VAR

fb := INT_TO_DINT(fb_raw);

IF fb <= 0 THEN
    ratio_alarm := TRUE;
ELSE
    fa := INT_TO_DINT(fa_raw);

    (* Alarm if fa/fb < 0.40 or fa/fb > 0.60 *)
    ratio_alarm := (5 * fa < 2 * fb) OR (5 * fa > 3 * fb);
END_IF;

END_FUNCTION_BLOCK
