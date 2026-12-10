FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT hp_switch : BOOL; ack_pb : BOOL; END_VAR
VAR_OUTPUT hp_alarm : BOOL; END_VAR
IF hp_switch THEN hp_alarm := TRUE; ELSIF ack_pb THEN hp_alarm := FALSE; END_IF;
END_FUNCTION_BLOCK
