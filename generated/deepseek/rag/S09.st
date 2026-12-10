FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
    start_pb : BOOL;
    stop_pb : BOOL;
END_VAR
VAR_OUTPUT
    pump_run : BOOL;
END_VAR
VAR
    start_delay : TON;
    running : BOOL := FALSE;
END_VAR

start_delay(IN := start_pb AND NOT stop_pb AND NOT running, PT := T#5s);

IF stop_pb THEN
    running := FALSE;
ELSIF start_delay.Q THEN
    running := TRUE;
END_IF;

pump_run := running;

END_FUNCTION_BLOCK
