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
  ack_edge : BOOL := FALSE;   (* rising edge of ack_pb, valid for one scan *)
  alarm_latch : BOOL := FALSE;
END_VAR

(* Rising-edge detection on the acknowledge pushbutton.
   A held button produces only one edge, so holding it while the
   switch is still tripped cannot clear the alarm later. *)
ack_edge := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

(* Set-dominant latch:
   - Any time the high-pressure switch is tripped, the alarm is set.
   - The alarm is cleared only by a fresh press of ack_pb (rising edge)
     occurring while the switch has already reset. *)
IF hp_switch THEN
  alarm_latch := TRUE;
ELSIF ack_edge THEN
  alarm_latch := FALSE;
END_IF;

hp_alarm := alarm_latch;

END_FUNCTION_BLOCK
