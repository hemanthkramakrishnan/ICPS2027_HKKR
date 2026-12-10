FUNCTION_BLOCK FillResume
VAR_INPUT
  fill_req     : BOOL;
  sensor_fault : BOOL;
  resume_pb    : BOOL;
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  resumeEdge     : R_TRIG;   (* rising edge of resume_pb, so a held button cannot auto-resume *)
  resume_pending : BOOL;     (* TRUE = fault occurred, waiting for operator resume *)
END_VAR

  resumeEdge(CLK := resume_pb);

  IF NOT fill_req THEN
    (* Request withdrawn: cancel any pending resume *)
    resume_pending := FALSE;
  ELSIF sensor_fault THEN
    (* Fault active during request: block filling until operator resumes *)
    resume_pending := TRUE;
  ELSIF resumeEdge.Q THEN
    (* Fault cleared and operator pressed resume *)
    resume_pending := FALSE;
  END_IF;

  fill_valve := fill_req AND NOT sensor_fault AND NOT resume_pending;

END_FUNCTION_BLOCK
