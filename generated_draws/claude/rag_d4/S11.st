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
  blocked     : BOOL := FALSE;  (* latched: waiting for operator resume after a fault *)
  resume_prev : BOOL := FALSE;  (* previous state of resume_pb for edge detection *)
  resume_edge : BOOL := FALSE;  (* rising edge of resume_pb *)
END_VAR

(* Rising edge detection of the resume push button, so a button held
   down during the fault cannot cause an automatic restart when the fault clears *)
resume_edge := resume_pb AND NOT resume_prev;
resume_prev := resume_pb;

IF NOT fill_req THEN
  (* Fill request removed: cancel any pending resume *)
  blocked := FALSE;
ELSIF sensor_fault THEN
  (* Fault while filling is requested: latch the block *)
  blocked := TRUE;
ELSIF blocked AND resume_edge THEN
  (* Fault cleared, request still active, operator acknowledges *)
  blocked := FALSE;
END_IF;

(* Valve open only when requested, no active fault and no pending resume *)
fill_valve := fill_req AND NOT sensor_fault AND NOT blocked;

END_FUNCTION_BLOCK
