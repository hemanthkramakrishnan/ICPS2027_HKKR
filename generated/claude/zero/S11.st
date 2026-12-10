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
  fault_latch  : BOOL := FALSE;  (* TRUE = fault occurred, waiting for operator resume *)
  resume_prev  : BOOL := FALSE;  (* previous state of resume_pb for edge detection *)
  resume_edge  : BOOL := FALSE;  (* rising edge of resume_pb *)
END_VAR

(* Rising edge detection on resume pushbutton (a held button cannot auto-resume) *)
resume_edge := resume_pb AND NOT resume_prev;
resume_prev := resume_pb;

(* Latch the fault condition: set while sensor_fault is active (highest priority) *)
IF sensor_fault THEN
  fault_latch := TRUE;
ELSIF NOT fill_req THEN
  (* Fill request withdrawn: cancel any pending resume.
     A new fill request starts as a fresh, deliberate request. *)
  fault_latch := FALSE;
ELSIF resume_edge THEN
  (* Fault cleared, request still active, operator confirms resume *)
  fault_latch := FALSE;
END_IF;

(* Valve output: only open with active request, no fault, and no pending resume *)
fill_valve := fill_req AND NOT sensor_fault AND NOT fault_latch;

END_FUNCTION_BLOCK
