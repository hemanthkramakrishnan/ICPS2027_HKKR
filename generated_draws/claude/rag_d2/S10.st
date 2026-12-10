FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ack_prev : BOOL := FALSE;  (* previous scan state of ack_pb *)
  ack_edge : BOOL;           (* rising edge of ack_pb *)
END_VAR

(* rising edge detection on acknowledge pushbutton *)
ack_edge := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

(* set: high-pressure switch trips the alarm (set dominant) *)
IF hp_switch THEN
  hp_alarm := TRUE;
(* reset: only a fresh press of ack_pb, and only once the switch has reset *)
ELSIF ack_edge THEN
  hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
