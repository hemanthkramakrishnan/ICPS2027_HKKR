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
  resume_required : BOOL := FALSE;
  resume_pb_prev : BOOL := FALSE;
  resume_pressed : BOOL;
END_VAR

resume_pressed := resume_pb AND NOT resume_pb_prev;

IF NOT fill_req THEN
    resume_required := FALSE;
ELSIF sensor_fault THEN
    resume_required := TRUE;
ELSIF resume_required AND resume_pressed THEN
    resume_required := FALSE;
END_IF;

fill_valve := fill_req AND NOT sensor_fault AND NOT resume_required;

resume_pb_prev := resume_pb;

END_FUNCTION_BLOCK
