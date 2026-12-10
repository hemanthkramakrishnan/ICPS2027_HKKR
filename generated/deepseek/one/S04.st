FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_real : REAL;
END_VAR

  temp_real := INT_TO_REAL(temp_raw) * 200.0 / 1023.0;
  heater_trip := temp_real > 150.0;

END_FUNCTION_BLOCK
