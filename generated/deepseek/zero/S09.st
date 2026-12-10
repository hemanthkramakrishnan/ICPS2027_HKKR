FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
    start_pb : BOOL;
    stop_pb : BOOL;
END_VAR
VAR_OUTPUT
    pump_run : BOOL;
END_VAR
VAR
    delay_count : INT := 0;
    run_state : BOOL := FALSE;
END_VAR

IF stop_pb THEN
    run_state := FALSE;
    delay_count := 0;
ELSIF NOT run_state THEN
    IF start_pb THEN
        delay_count := delay_count + 1;
        IF delay_count >= 50 THEN (* 5 s / 100 ms = 50 scans *)
            run_state := TRUE;
            delay_count := 0;
        END_IF;
    ELSE
        delay_count := 0;
    END_IF;
END_IF;

pump_run := run_state;
END_FUNCTION_BLOCK
