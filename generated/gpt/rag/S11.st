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
    resume_prev : BOOL := FALSE;
    resume_rise : BOOL;
END_VAR

(* Detect a new press; holding the button through a fault cannot resume. *)
resume_rise := resume_pb AND NOT resume_prev;
resume_prev := resume_pb;

IF NOT fill_req THEN
    resume_pending := FALSE;
ELSIF sensor_fault THEN
    resume_pending := TRUE;
ELSIF resume_pending AND resume_rise THEN
    resume_pending := FALSE;
END_IF;

fill_valve := fill_req AND NOT sensor_fault AND NOT resume_pending;

END_FUNCTION_BLOCK
