FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ack_prev : BOOL := FALSE;   (* ack_pb state from previous scan *)
  ack_edge : BOOL := FALSE;   (* rising edge of ack_pb this scan *)
END_VAR

(* Detect a fresh press of the acknowledge pushbutton *)
ack_edge := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

(* Set: high-pressure switch trips the alarm (set has priority) *)
IF hp_switch THEN
  hp_alarm := TRUE;
(* Reset: only on a fresh ack press, and only once the switch has reset *)
ELSIF ack_edge THEN
  hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
