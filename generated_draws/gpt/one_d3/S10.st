FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ackRise : R_TRIG;
END_VAR

ackRise(CLK := ack_pb);

IF hp_switch THEN
  hp_alarm := TRUE;
ELSIF ackRise.Q THEN
  hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
