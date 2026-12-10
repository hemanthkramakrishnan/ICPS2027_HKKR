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
  pending_resume : BOOL := FALSE;
  resume_pb_old : BOOL := FALSE;
END_VAR

IF NOT fill_req THEN
    pending_resume := FALSE;
ELSIF sensor_fault THEN
    pending_resume := TRUE;
ELSIF resume_pb AND NOT resume_pb_old THEN
    pending_resume := FALSE;
END_IF;

fill_valve := fill_req AND NOT sensor_fault AND NOT pending_resume;

resume_pb_old := resume_pb;
