FUNCTION_BLOCK TankHighAlarm
VAR_INPUT level_raw : INT; END_VAR
VAR_OUTPUT high_alarm : BOOL; END_VAR
VAR p : INT; END_VAR
p := level_raw * 100 / 1023;
high_alarm := p >= 80;
END_FUNCTION_BLOCK
