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
  blocked : BOOL := FALSE;      (* TRUE = fault occurred, waiting for operator resume *)
  resume_prev : BOOL := FALSE;  (* previous state of resume_pb for edge detection *)
  resume_edge : BOOL;
END_VAR

(* rising edge detection of the resume push button *)
resume_edge := resume_pb AND NOT resume_prev;
resume_prev := resume_pb;

IF NOT fill_req THEN
  (* request withdrawn: cancel any pending resume *)
  blocked := FALSE;
ELSIF sensor_fault THEN
  (* fault during request: latch the block, operator must resume afterwards *)
  blocked := TRUE;
ELSIF blocked AND resume_edge THEN
  (* fault cleared and operator pressed resume (new press required) *)
  blocked := FALSE;
END_IF;

(* valve open only when requested, no fault present and no pending resume *)
fill_valve := fill_req AND NOT sensor_fault AND NOT blocked;

END_FUNCTION_BLOCK
