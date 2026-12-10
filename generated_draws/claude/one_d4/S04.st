FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_degC : REAL;            (* scaled temperature *)
  signal_fault : BOOL;         (* raw value outside valid transmitter range *)
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  TEMP_SPAN  : REAL := 200.0;  (* degrees C at RAW_MAX *)
  TRIP_LIMIT : REAL := 150.0;  (* degrees C *)
END_VAR

  (* Linear scaling done in REAL to avoid INT overflow (1023 * 200 > 32767) *)
  temp_degC := INT_TO_REAL(temp_raw) * TEMP_SPAN / INT_TO_REAL(RAW_MAX);

  (* Fail-safe: an out-of-range signal (broken wire / transmitter fault) trips the heater *)
  signal_fault := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

  (* Trip whenever the temperature exceeds the limit *)
  heater_trip := (temp_degC > TRIP_LIMIT) OR signal_fault;

END_FUNCTION_BLOCK
