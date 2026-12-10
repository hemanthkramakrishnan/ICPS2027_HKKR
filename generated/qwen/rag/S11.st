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
  last_resume_pb : BOOL := FALSE;
  resume_pressed : BOOL;
END_VAR

resume_pressed := resume_pb AND NOT last_resume_pb;
last_resume_pb := resume_pb;

IF NOT fill_req THEN
    pending_resume := FALSE;
    fill_valve := FALSE;
ELSIF sensor_fault THEN
    pending_resume := TRUE;
    fill_valve := FALSE;
ELSE
    IF pending_resume AND resume_pressed THEN
        pending_resume := FALSE;
    END_IF;
    fill_valve := NOT pending_resume;
END_IF;

END_FUNCTION_BLOCK
