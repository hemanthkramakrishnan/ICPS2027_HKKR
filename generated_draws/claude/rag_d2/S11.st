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
  blocked : BOOL := FALSE;     (* TRUE = fault occurred, waiting for operator resume *)
  resume_prev : BOOL := FALSE; (* previous state of resume_pb for edge detection *)
  resume_edge : BOOL := FALSE;
END_VAR

(* Rising edge of resume pushbutton: a button held during the fault
   must not cause an automatic restart when the fault clears *)
resume_edge := resume_pb AND NOT resume_prev;
resume_prev := resume_pb;

IF NOT fill_req THEN
  (* Request withdrawn: cancel any pending resume *)
  blocked := FALSE;
ELSIF sensor_fault THEN
  (* Fault while filling is requested: inhibit and require operator resume *)
  blocked := TRUE;
ELSIF blocked AND resume_edge THEN
  (* Fault cleared and operator acknowledged with resume *)
  blocked := FALSE;
END_IF;

(* Valve open only when requested, no fault present, and not awaiting resume *)
fill_valve := fill_req AND NOT sensor_fault AND NOT blocked;

END_FUNCTION_BLOCK
