FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR

  (* 150 C corresponds to 767.25 counts, so trip at 768 counts or higher *)
  heater_trip := temp_raw >= 768;

END_FUNCTION_BLOCK
