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
  fault_latched : BOOL := FALSE;  (* TRUE = fault seen, waiting for operator resume *)
  resume_prev   : BOOL := FALSE;  (* previous state of resume_pb for edge detection *)
  resume_edge   : BOOL := FALSE;
END_VAR

(* Rising-edge detection on resume push button:
   a button held down during the fault must not cause an automatic restart *)
resume_edge := resume_pb AND NOT resume_prev;
resume_prev := resume_pb;

IF NOT fill_req THEN
  (* Fill request removed: cancel any pending resume and close valve *)
  fault_latched := FALSE;
ELSIF sensor_fault THEN
  (* Fault active during a fill request: latch the trip *)
  fault_latched := TRUE;
ELSIF fault_latched AND resume_edge THEN
  (* Fault cleared, request still present, operator acknowledges *)
  fault_latched := FALSE;
END_IF;

(* Valve only open with active request, no fault and no pending resume *)
fill_valve := fill_req AND NOT sensor_fault AND NOT fault_latched;

END_FUNCTION_BLOCK
