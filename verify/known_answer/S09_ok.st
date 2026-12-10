FUNCTION_BLOCK PumpStartDelay
VAR_INPUT start_pb : BOOL; stop_pb : BOOL; END_VAR
VAR_OUTPUT pump_run : BOOL; END_VAR
VAR t : TON; END_VAR
t(IN := start_pb AND NOT stop_pb AND NOT pump_run, PT := T#5s);
IF stop_pb THEN pump_run := FALSE; ELSIF t.Q THEN pump_run := TRUE; END_IF;
END_FUNCTION_BLOCK
