FUNCTION_BLOCK TankAlarm
VAR_INPUT
  adc : INT;          (* raw 10-bit analog reading, 0..1023 *)
END_VAR
VAR_OUTPUT
  Alarm : BOOL;
END_VAR
VAR
  prod    : DINT;
  percent : DINT;
END_VAR
  prod    := INT_TO_DINT(adc) * 100;
  percent := prod / 1023;
  Alarm   := percent >= 80;
END_FUNCTION_BLOCK

PROGRAM Main
VAR
  ta : TankAlarm;
END_VAR
  ta(adc := 0);
END_PROGRAM

CONFIGURATION Cfg
  RESOURCE Res ON PLC
    TASK t(INTERVAL := T#100ms, PRIORITY := 0);
    PROGRAM inst WITH t : Main;
  END_RESOURCE
END_CONFIGURATION
