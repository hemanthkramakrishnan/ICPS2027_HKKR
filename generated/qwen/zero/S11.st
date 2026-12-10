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
    resume_pb_prev : BOOL := FALSE;
END_VAR

IF NOT fill_req THEN
    pending_resume := FALSE;
    fill_valve := FALSE;
ELSIF sensor_fault THEN
    pending_resume := TRUE;
    fill_valve := FALSE;
ELSE
    IF pending_resume AND resume_pb AND NOT resume_pb_prev THEN
        pending_resume := FALSE;
    END_IF;

    fill_valve := NOT pending_resume;
END_IF;

resume_pb_prev := resume_pb;

END_FUNCTION_BLOCK
