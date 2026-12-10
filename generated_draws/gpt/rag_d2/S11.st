FUNCTION_BLOCK FillResume
VAR_INPUT
    fill_req : BOOL;
    sensor_fault : BOOL;
    resume_pb : BOOL;
END_VAR
VAR_OUTPUT
    fill_valve : BOOL;
END_VAR
VAR
    resume_required : BOOL := FALSE;
    resume_pb_prev : BOOL := FALSE;
END_VAR

(* Request cancellation takes priority over any pending resume. *)
IF NOT fill_req THEN
    resume_required := FALSE;
ELSIF sensor_fault THEN
    resume_required := TRUE;
ELSIF resume_pb AND NOT resume_pb_prev THEN
    (* Accept only a new button press while the fault is clear. *)
    resume_required := FALSE;
END_IF;

fill_valve := fill_req AND NOT sensor_fault AND NOT resume_required;

(* Track the button every scan, including during faults. *)
resume_pb_prev := resume_pb;

END_FUNCTION_BLOCK
