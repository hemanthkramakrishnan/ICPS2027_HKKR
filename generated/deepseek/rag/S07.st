FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR
  ratio : REAL;
END_VAR

IF fb_raw = 0 THEN
  ratio_alarm := TRUE;
ELSE
  ratio := INT_TO_REAL(fa_raw) / INT_TO_REAL(fb_raw);
  IF ratio < 0.40 OR ratio > 0.60 THEN
    ratio_alarm := TRUE;
  ELSE
    ratio_alarm := FALSE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
