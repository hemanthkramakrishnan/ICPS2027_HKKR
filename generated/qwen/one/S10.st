FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb    : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  latched  : BOOL;
  ack_prev : BOOL;
  ack_rise : BOOL;
END_VAR

ack_rise := ack_pb AND NOT ack_prev;

IF hp_switch THEN
  latched := TRUE;
ELSIF ack_rise THEN
  latched := FALSE;
END_IF;

ack_prev := ack_pb;
hp_alarm := latched;

END_FUNCTION_BLOCK
