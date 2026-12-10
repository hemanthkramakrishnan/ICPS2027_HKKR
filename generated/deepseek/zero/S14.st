FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    fill_valve : BOOL;
END_VAR
VAR
    fill_state : BOOL := FALSE;
END_VAR
BEGIN
    (* 40% of 1023 = 409.2, so raw <= 409 means level is below 40% *)
    (* 60% of 1023 = 613.8, so raw >= 614 means level is above 60% *)
    IF level_raw <= 409 THEN
        fill_state := TRUE;   (* open fill valve *)
    ELSIF level_raw >= 614 THEN
        fill_state := FALSE;  (* close fill valve *)
    END_IF;

    fill_valve := fill_state; (* keep previous state between thresholds *)
END_FUNCTION_BLOCK
