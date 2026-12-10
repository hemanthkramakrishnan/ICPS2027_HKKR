FUNCTION_BLOCK BlendRatio
VAR_INPUT fa_raw : INT; fb_raw : INT; END_VAR
VAR_OUTPUT ratio_alarm : BOOL; END_VAR
IF fb_raw = 0 THEN ratio_alarm := TRUE;
ELSE ratio_alarm := (INT_TO_DINT(fa_raw)*100 < INT_TO_DINT(fb_raw)*40) OR (INT_TO_DINT(fa_raw)*100 > INT_TO_DINT(fb_raw)*60); END_IF;
END_FUNCTION_BLOCK
