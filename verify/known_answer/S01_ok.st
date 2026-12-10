FUNCTION_BLOCK TankHighAlarm
VAR_INPUT level_raw : INT; END_VAR
VAR_OUTPUT high_alarm : BOOL; END_VAR
high_alarm := INT_TO_DINT(level_raw) * 100 >= 81840;
END_FUNCTION_BLOCK
