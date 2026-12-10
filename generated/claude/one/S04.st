FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_degC   : REAL;              (* scaled temperature *)
  signal_bad  : BOOL;              (* raw value outside valid range *)
END_VAR
VAR CONSTANT
  RAW_MIN     : INT  := 0;
  RAW_MAX     : INT  := 1023;
  SPAN_DEGC   : REAL := 200.0;
  TRIP_DEGC   : REAL := 150.0;
END_VAR

  (* Validate the raw signal: out-of-range counts indicate a transmitter
     or wiring fault. Fail safe by tripping the heater. *)
  signal_bad := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

  (* Linear scaling in REAL to avoid INT overflow (1023 * 200 > 32767) *)
  temp_degC := INT_TO_REAL(temp_raw) * SPAN_DEGC / INT_TO_REAL(RAW_MAX);

  (* Trip whenever temperature exceeds 150 C, or on invalid signal *)
  heater_trip := signal_bad OR (temp_degC > TRIP_DEGC);

END_FUNCTION_BLOCK
