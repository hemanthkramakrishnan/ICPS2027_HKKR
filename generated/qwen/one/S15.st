FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  s0 : DINT := 0;
  s1 : DINT := 0;
  s2 : DINT := 0;
  s3 : DINT := 0;
  total : DINT := 0;
END_VAR

s3 := s2;
s2 := s1;
s1 := s0;
s0 := INT_TO_DINT(level_raw);

total := s0 + s1 + s2 + s3;

high_alarm := total >= 3069;
END_FUNCTION_BLOCK
