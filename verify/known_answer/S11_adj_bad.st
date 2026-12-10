FUNCTION_BLOCK FillResume
VAR_INPUT fill_req : BOOL; sensor_fault : BOOL; resume_pb : BOOL; END_VAR
VAR_OUTPUT fill_valve : BOOL; END_VAR
(* auto-resumes as soon as the fault clears: violates both readings *)
fill_valve := fill_req AND NOT sensor_fault;
END_FUNCTION_BLOCK
