FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ack_prev : BOOL := TRUE;
  ack_rise : BOOL;
  alarm : BOOL;
END_VAR

ack_rise := ack_pb AND NOT ack_prev;

IF hp_switch THEN
  alarm := TRUE;
ELSIF ack_rise AND NOT hp_switch THEN
  alarm := FALSE;
END_IF;

ack_prev := ack_pb;
hp_alarm := alarm;

END_FUNCTION_BLOCK
