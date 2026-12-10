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
  blocked   : BOOL;      (* TRUE = fault occurred, waiting for operator resume *)
  resumeEdge : R_TRIG;   (* rising edge of resume push button *)
END_VAR

  resumeEdge(CLK := resume_pb);

  IF NOT fill_req THEN
    (* Fill request withdrawn: cancel any pending resume *)
    blocked := FALSE;
  ELSIF sensor_fault THEN
    (* Fault active while filling is requested: latch block *)
    blocked := TRUE;
  ELSIF blocked AND resumeEdge.Q THEN
    (* Fault cleared and operator explicitly resumes *)
    blocked := FALSE;
  END_IF;

  fill_valve := fill_req AND NOT sensor_fault AND NOT blocked;

END_FUNCTION_BLOCK
