FUNCTION_BLOCK AlarmLatchAck
VAR_INPUT
    hp_switch : BOOL;   (* high-pressure switch, TRUE = tripped *)
    ack_pb    : BOOL;   (* operator acknowledge push button *)
END_VAR
VAR_OUTPUT
    hp_alarm  : BOOL;   (* latched high-pressure alarm *)
END_VAR
VAR
    ack_prev  : BOOL;   (* previous scan state of ack_pb *)
    ack_edge  : BOOL;   (* rising edge of ack_pb (fresh press) *)
END_VAR

(* detect a fresh press of the acknowledge button *)
ack_edge := ack_pb AND NOT ack_prev;
ack_prev := ack_pb;

(* latch / acknowledge logic *)
IF hp_switch THEN
    (* switch tripped: set alarm, acknowledge has no effect *)
    hp_alarm := TRUE;
ELSIF ack_edge THEN
    (* switch has reset and operator made a fresh press: clear alarm *)
    hp_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
