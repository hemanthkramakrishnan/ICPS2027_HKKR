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
    resume_pending : BOOL := FALSE;
    resume_pb_prev : BOOL := FALSE;
    resume_rise : BOOL;
END_VAR

(* Track the pushbutton every scan, including during faults. *)
resume_rise := resume_pb AND NOT resume_pb_prev;
resume_pb_prev := resume_pb;

fill_valve := FALSE;

IF NOT fill_req THEN
    (* Cancelling the request also cancels any pending resume. *)
    resume_pending := FALSE;
ELSIF sensor_fault THEN
    (* A resume press during a fault is not accepted. *)
    resume_pending := TRUE;
ELSE
    IF resume_pending AND resume_rise THEN
        resume_pending := FALSE;
    END_IF;

    fill_valve := NOT resume_pending;
END_IF;

END_FUNCTION_BLOCK
