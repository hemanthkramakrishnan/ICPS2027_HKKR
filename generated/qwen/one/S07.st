FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR

IF fb_raw <= 0 THEN
  ratio_alarm := TRUE;
ELSE
  ratio_alarm := (5 * INT_TO_DINT(fa_raw) < 2 * INT_TO_DINT(fb_raw))
              OR (5 * INT_TO_DINT(fa_raw) > 3 * INT_TO_DINT(fb_raw));
END_IF;

END_FUNCTION_BLOCK
