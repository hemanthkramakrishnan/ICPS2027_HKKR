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
  resumeEdge   : R_TRIG;   (* edge detection: a held button cannot cause auto-resume *)
  blocked      : BOOL;     (* TRUE = fault occurred, waiting for operator resume *)
END_VAR

  resumeEdge(CLK := resume_pb);

  IF NOT fill_req THEN
    (* Fill request withdrawn: cancel any pending resume / interlock state *)
    blocked := FALSE;
  ELSIF sensor_fault THEN
    (* Fault active while filling is requested: block and require operator resume *)
    blocked := TRUE;
  ELSIF blocked AND resumeEdge.Q THEN
    (* Fault has cleared and operator pressed resume *)
    blocked := FALSE;
  END_IF;

  (* Valve open only when requested, no fault present, and not awaiting resume *)
  fill_valve := fill_req AND NOT sensor_fault AND NOT blocked;

END_FUNCTION_BLOCK
