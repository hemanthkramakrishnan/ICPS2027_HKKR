FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ack_edge : R_TRIG;
END_VAR

ack_edge(CLK := ack_pb);

IF hp_switch THEN
  hp_alarm := TRUE;
ELSIF ack_edge.Q THEN
  hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
