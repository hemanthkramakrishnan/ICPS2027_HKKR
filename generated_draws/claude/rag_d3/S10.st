FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
  hp_switch : BOOL;   (* TRUE = high pressure tripped *)
  ack_pb : BOOL;      (* operator acknowledge pushbutton *)
END_VAR
VAR_OUTPUT
  hp_alarm : BOOL;    (* latched high-pressure alarm *)
END_VAR
VAR
  ack_prev : BOOL;    (* ack_pb state from previous scan *)
  ack_edge : BOOL;    (* rising edge of ack_pb this scan *)
END_VAR

(* Rising edge detection of the acknowledge pushbutton.
   Only a fresh press (FALSE -> TRUE transition) counts as an acknowledge. *)
ack_edge := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

IF hp_switch THEN
  (* Switch tripped: set / hold the alarm. A press while tripped is ignored
     and consumed, so holding the button cannot clear the alarm later. *)
  hp_alarm := TRUE;
ELSIF ack_edge THEN
  (* Switch has reset and the operator made a fresh press: clear the alarm *)
  hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
