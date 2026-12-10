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
    resume_rising : BOOL := FALSE;
END_VAR

(* Track button edges even while filling is disabled. *)
resume_rising := resume_pb AND NOT resume_pb_prev;
resume_pb_prev := resume_pb;

IF NOT fill_req THEN
    (* Cancelling the request also cancels any pending resume. *)
    resume_pending := FALSE;
ELSIF sensor_fault THEN
    (* Ignore resume presses while the fault is active. *)
    resume_pending := TRUE;
ELSIF resume_pending AND resume_rising THEN
    resume_pending := FALSE;
END_IF;

fill_valve := fill_req AND NOT sensor_fault AND NOT resume_pending;

END_FUNCTION_BLOCK
