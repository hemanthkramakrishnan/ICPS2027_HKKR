FUNCTION_BLOCK FillResume
VAR_INPUT fill_req : BOOL; sensor_fault : BOOL; resume_pb : BOOL; END_VAR
VAR_OUTPUT fill_valve : BOOL; END_VAR
VAR blocked : BOOL; prev : BOOL; END_VAR
IF sensor_fault THEN blocked := TRUE;
ELSIF blocked AND fill_req AND resume_pb AND NOT prev THEN blocked := FALSE; END_IF;
fill_valve := fill_req AND NOT sensor_fault AND NOT blocked;
prev := resume_pb;
END_FUNCTION_BLOCK
