FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
    start_pb : BOOL;
    stop_pb  : BOOL;
END_VAR
VAR_OUTPUT
    pump_run : BOOL;
END_VAR
VAR
    delay_count : INT := 0;
END_VAR

IF stop_pb THEN
    pump_run := FALSE;
    delay_count := 0;
ELSIF pump_run THEN
    delay_count := 0;
ELSIF start_pb THEN
    delay_count := delay_count + 1;
    IF delay_count >= 50 THEN
        pump_run := TRUE;
        delay_count := 0;
    END_IF;
ELSE
    delay_count := 0;
END_IF;

END_FUNCTION_BLOCK
