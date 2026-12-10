FUNCTION_BLOCK LevelHysteresis
VAR_INPUT level_raw : INT; END_VAR
VAR_OUTPUT fill_valve : BOOL; END_VAR
IF INT_TO_DINT(level_raw)*100 < 40920 THEN fill_valve := TRUE;
ELSIF INT_TO_DINT(level_raw)*100 > 61380 THEN fill_valve := FALSE; END_IF;
END_FUNCTION_BLOCK
