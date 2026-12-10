FUNCTION_BLOCK OverTempTrip
VAR_INPUT
    temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
    heater_trip : BOOL;
END_VAR

heater_trip := (INT_TO_REAL(temp_raw) * 200.0 / 1023.0) > 150.0;

END_FUNCTION_BLOCK
