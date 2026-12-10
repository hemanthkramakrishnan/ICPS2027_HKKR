FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  alarm_latch : BOOL := FALSE;
  ack_prev    : BOOL := FALSE;
END_VAR

IF hp_switch THEN
    alarm_latch := TRUE;
END_IF;

IF alarm_latch AND NOT hp_switch AND ack_pb AND NOT ack_prev THEN
    alarm_latch := FALSE;
END_IF;

ack_prev := ack_pb;
hp_alarm := alarm_latch;

END_FUNCTION_BLOCK
