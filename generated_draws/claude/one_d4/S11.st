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
  blocked    : BOOL;   (* TRUE = fault occurred, waiting for operator resume *)
  resumeEdge : R_TRIG;
END_VAR

  resumeEdge(CLK := resume_pb);

  IF NOT fill_req THEN
    (* Request withdrawn: cancel any pending resume. A new request starts fresh. *)
    blocked := FALSE;
  ELSIF sensor_fault THEN
    (* Fault while filling is requested: block filling. *)
    blocked := TRUE;
  ELSIF blocked AND resumeEdge.Q THEN
    (* Fault is clear and the operator pressed resume. *)
    blocked := FALSE;
  END_IF;

  fill_valve := fill_req AND NOT sensor_fault AND NOT blocked;

END_FUNCTION_BLOCK
