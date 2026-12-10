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
END_VAR

(* Rising-edge detection of the acknowledge pushbutton:
   only a fresh press (FALSE -> TRUE transition) can acknowledge *)
ack_rise := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

IF hp_switch THEN
  (* Switch tripped: set / hold the alarm; acknowledge is ignored *)
  hp_alarm := TRUE;
ELSIF hp_alarm AND ack_rise THEN
  (* Switch has reset and the operator made a fresh press: clear alarm *)
  hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
