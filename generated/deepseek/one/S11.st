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
    fill_valve := FALSE;
    pending_resume := FALSE;
  ELSE
    IF sensor_fault THEN
      fill_valve := FALSE;
      pending_resume := TRUE;
    ELSE
      IF pending_resume THEN
        IF resume_pb AND NOT resume_pb_prev THEN
          pending_resume := FALSE;
          fill_valve := TRUE;
        ELSE
          fill_valve := FALSE;
        END_IF;
      ELSE
        fill_valve := TRUE;
      END_IF;
    END_IF;
  END_IF;

  resume_pb_prev := resume_pb;
END_FUNCTION_BLOCK
