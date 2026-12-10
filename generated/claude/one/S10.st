FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb    : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ackEdge : R_TRIG;
END_VAR
  (* Detect a fresh press of the acknowledge button. *)
  ackEdge(CLK := ack_pb);

  IF hp_switch THEN
    (* Set has priority: the alarm latches while the switch is tripped. *)
    hp_alarm := TRUE;
  ELSIF ackEdge.Q THEN
    (* Clear only on a rising edge of ack_pb after the switch has reset.
       A button held down while tripped produces no new edge, so it
       cannot clear the alarm when the switch later resets. *)
    hp_alarm := FALSE;
  END_IF;
END_FUNCTION_BLOCK
