FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb    : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ackEdge  : R_TRIG;   (* detects a fresh press of ack_pb *)
  alarmMem : BOOL;     (* internal latched alarm state *)
END_VAR

  (* Rising-edge detection: holding ack_pb never produces another pulse *)
  ackEdge(CLK := ack_pb);

  IF hp_switch THEN
    (* Set dominates: alarm latches while the switch is tripped *)
    alarmMem := TRUE;
  ELSIF ackEdge.Q THEN
    (* Clear only on a fresh press, and only once the switch has reset *)
    alarmMem := FALSE;
  END_IF;

  hp_alarm := alarmMem;

END_FUNCTION_BLOCK
