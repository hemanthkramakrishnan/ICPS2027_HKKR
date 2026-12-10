FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb    : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ackEdge  : R_TRIG;   (* rising edge detector: a fresh press is required *)
  alarmMem : BOOL;     (* internal alarm latch *)
END_VAR

  (* Detect a fresh press of the acknowledge pushbutton *)
  ackEdge(CLK := ack_pb);

  (* Set has priority: while hp_switch is tripped the alarm is forced on.
     Reset only on a rising edge of ack_pb while hp_switch is reset.
     Holding ack_pb through the switch reset produces no new edge,
     so the alarm stays latched until ack_pb is released and pressed again. *)
  IF hp_switch THEN
    alarmMem := TRUE;
  ELSIF ackEdge.Q THEN
    alarmMem := FALSE;
  END_IF;

  hp_alarm := alarmMem;

END_FUNCTION_BLOCK
