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
  resume_pending : BOOL := FALSE;
  resume_edge : R_TRIG;
END_VAR

resume_edge(CLK := resume_pb);

IF NOT fill_req THEN
  resume_pending := FALSE;
ELSIF sensor_fault THEN
  resume_pending := TRUE;
ELSIF resume_edge.Q THEN
  resume_pending := FALSE;
END_IF;

fill_valve := fill_req AND NOT sensor_fault AND NOT resume_pending;

END_FUNCTION_BLOCK
