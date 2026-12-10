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
END_VAR

(* Trip takes priority; acknowledgement requires a fresh rising edge. *)
IF hp_switch THEN
    hp_alarm := TRUE;
ELSIF ack_pb AND NOT ack_prev THEN
    hp_alarm := FALSE;
END_IF;

(* Track the button every scan, including while the switch is tripped. *)
ack_prev := ack_pb;

END_FUNCTION_BLOCK
