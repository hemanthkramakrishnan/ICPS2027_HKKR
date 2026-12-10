FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb    : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ackEdge : R_TRIG;   (* only a fresh press of ack_pb is accepted *)
END_VAR
  (* Evaluate the acknowledge edge every scan, so a held button is consumed *)
  ackEdge(CLK := ack_pb);

  IF hp_switch THEN
    (* Set has priority: the alarm latches while the switch is tripped *)
    hp_alarm := TRUE;
  ELSIF ackEdge.Q THEN
    (* Switch has reset and the operator made a fresh press: clear the alarm *)
    hp_alarm := FALSE;
  END_IF;
END_FUNCTION_BLOCK
