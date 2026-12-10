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
  hold_latched : BOOL := FALSE;   (* fault occurred during request, waiting for operator resume *)
  resume_prev  : BOOL := FALSE;   (* previous state of resume_pb for edge detection *)
  resume_edge  : BOOL := FALSE;   (* rising edge of resume_pb *)
END_VAR

(* Rising edge detection of resume push button,
   so a stuck/held button cannot bypass the resume requirement *)
resume_edge := resume_pb AND NOT resume_prev;
resume_prev := resume_pb;

IF NOT fill_req THEN
  (* Fill request withdrawn: cancel any pending resume.
     A new fill request starts fresh. *)
  hold_latched := FALSE;
ELSIF sensor_fault THEN
  (* Fault while filling is requested: latch the hold.
     Resume presses during the fault are ignored. *)
  hold_latched := TRUE;
ELSIF hold_latched AND resume_edge THEN
  (* Fault has cleared and operator explicitly resumes *)
  hold_latched := FALSE;
END_IF;

(* Valve open only when requested, no fault present and no pending hold *)
fill_valve := fill_req AND NOT sensor_fault AND NOT hold_latched;

END_FUNCTION_BLOCK
