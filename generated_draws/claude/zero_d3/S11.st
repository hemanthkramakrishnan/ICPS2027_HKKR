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
  resume_trig : R_TRIG;      (* edge detection: a held button cannot auto-resume *)
  wait_resume : BOOL;        (* latched: fault occurred, operator resume required *)
END_VAR

resume_trig(CLK := resume_pb);

IF sensor_fault THEN
  (* Fault active: block filling and require operator resume afterwards *)
  wait_resume := TRUE;
ELSIF NOT fill_req THEN
  (* Fill request removed: cancel any pending resume *)
  wait_resume := FALSE;
ELSIF resume_trig.Q THEN
  (* Fault cleared, request still active, operator confirms resume *)
  wait_resume := FALSE;
END_IF;

fill_valve := fill_req AND NOT sensor_fault AND NOT wait_resume;

END_FUNCTION_BLOCK
