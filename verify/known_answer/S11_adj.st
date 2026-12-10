FUNCTION_BLOCK FillResume
VAR_INPUT fill_req : BOOL; sensor_fault : BOOL; resume_pb : BOOL; END_VAR
VAR_OUTPUT fill_valve : BOOL; END_VAR
VAR owed : BOOL; prev : BOOL; END_VAR
(* engineer's ruling: resume owed only for a fault during a fill request; withdrawal cancels it *)
IF NOT fill_req THEN owed := FALSE;
ELSIF sensor_fault THEN owed := TRUE;
ELSIF owed AND resume_pb AND NOT prev THEN owed := FALSE; END_IF;
fill_valve := fill_req AND NOT sensor_fault AND NOT owed;
prev := resume_pb;
END_FUNCTION_BLOCK
