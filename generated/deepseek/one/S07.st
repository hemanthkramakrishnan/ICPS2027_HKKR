FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR
  fa_scaled : INT;
  fb_low    : INT;
  fb_high   : INT;
END_VAR

  IF fb_raw = 0 THEN
    ratio_alarm := TRUE;   (* ratio undefined when FB is zero *)
  ELSE
    (* Compare 10*FA to 4*FB and 6*FB to avoid floating point boundary issues *)
    fa_scaled := fa_raw * 10;
    fb_low    := fb_raw * 4;
    fb_high   := fb_raw * 6;

    IF (fa_scaled < fb_low) OR (fa_scaled > fb_high) THEN
      ratio_alarm := TRUE;
    ELSE
      ratio_alarm := FALSE;
    END_IF;
  END_IF;
END_FUNCTION_BLOCK
