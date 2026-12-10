FUNCTION_BLOCK AveragedAlarm
VAR_INPUT level_raw : INT; END_VAR
VAR_OUTPUT high_alarm : BOOL; END_VAR
VAR b0, b1, b2 : INT; s : INT; END_VAR
s := level_raw + b0 + b1 + b2;
high_alarm := INT_TO_DINT(s * 100 / 4) >= 76725;
b2 := b1; b1 := b0; b0 := level_raw;
END_FUNCTION_BLOCK
