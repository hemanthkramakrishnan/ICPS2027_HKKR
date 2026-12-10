FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
    hp_switch : BOOL;
    ack_pb : BOOL;
END_VAR
VAR_OUTPUT
    hp_alarm : BOOL;
END_VAR
VAR
    ack_prev : BOOL;
END_VAR

IF hp_switch THEN
    hp_alarm := TRUE;
ELSIF hp_alarm AND NOT hp_switch AND ack_pb AND NOT ack_prev THEN
    hp_alarm := FALSE;
END_IF;

ack_prev := ack_pb;

END_FUNCTION_BLOCK
