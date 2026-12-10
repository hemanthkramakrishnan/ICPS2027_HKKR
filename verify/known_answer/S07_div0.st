FUNCTION_BLOCK BlendRatio
VAR_INPUT fa_raw : INT; fb_raw : INT; END_VAR
VAR_OUTPUT ratio_alarm : BOOL; END_VAR
VAR r : DINT; END_VAR
r := INT_TO_DINT(fa_raw) * 100 / INT_TO_DINT(fb_raw);   (* unguarded division, result unused *)
ratio_alarm := (fb_raw = 0) OR (INT_TO_DINT(fa_raw)*100 < INT_TO_DINT(fb_raw)*40) OR (INT_TO_DINT(fa_raw)*100 > INT_TO_DINT(fb_raw)*60);
END_FUNCTION_BLOCK
