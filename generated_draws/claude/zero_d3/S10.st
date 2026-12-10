FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ack_prev : BOOL := FALSE;   (* previous scan state of ack_pb *)
  ack_rise : BOOL := FALSE;   (* rising edge of ack_pb this scan *)
  alarm_latch : BOOL := FALSE;
END_VAR

(* Rising-edge detection on the acknowledge pushbutton.
   A held button produces only one edge, so holding ack_pb while
   the switch is tripped cannot clear the alarm later. *)
ack_rise := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

IF hp_switch THEN
  (* Switch tripped: set / keep the alarm latched (set dominant) *)
  alarm_latch := TRUE;
ELSIF alarm_latch AND ack_rise THEN
  (* Switch has reset and a fresh acknowledge press occurred *)
  alarm_latch := FALSE;
END_IF;

hp_alarm := alarm_latch;

END_FUNCTION_BLOCK
