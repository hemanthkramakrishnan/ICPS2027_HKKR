FUNCTION_BLOCK AveragedAlarm
VAR_INPUT level_raw : INT; END_VAR
VAR_OUTPUT high_alarm : BOOL; END_VAR
VAR b0, b1, b2 : INT; s : DINT; END_VAR
s := INT_TO_DINT(level_raw) + INT_TO_DINT(b0) + INT_TO_DINT(b1) + INT_TO_DINT(b2);
high_alarm := s * 100 >= 306900;
b2 := b1; b1 := b0; b0 := level_raw;
END_FUNCTION_BLOCK
