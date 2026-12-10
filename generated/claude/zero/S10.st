FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;
  ack_pb : BOOL;
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;
END_VAR
VAR
  ack_prev : BOOL := FALSE;
  ack_rise : BOOL := FALSE;
  alarm_latch : BOOL := FALSE;
END_VAR

(* Rising-edge detection on acknowledge pushbutton *)
ack_rise := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

(* Set-dominant latch:
   - hp_switch tripped always sets (and holds) the alarm
   - a fresh press of ack_pb clears it only when hp_switch has reset *)
IF hp_switch THEN
  alarm_latch := TRUE;
ELSIF ack_rise THEN
  alarm_latch := FALSE;
END_IF;

hp_alarm := alarm_latch;

END_FUNCTION_BLOCK
