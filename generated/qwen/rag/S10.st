FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
    hp_switch : BOOL;
    ack_pb : BOOL;
END_VAR
VAR_OUTPUT
    hp_alarm : BOOL;
END_VAR
VAR
    init : BOOL := FALSE;
    ack_last : BOOL;
    ack_rise : BOOL;
END_VAR

IF NOT init THEN
    init := TRUE;
    ack_last := ack_pb;
END_IF;

ack_rise := ack_pb AND NOT ack_last;

IF hp_switch THEN
    hp_alarm := TRUE;
ELSIF ack_rise THEN
    hp_alarm := FALSE;
END_IF;

ack_last := ack_pb;

END_FUNCTION_BLOCK
