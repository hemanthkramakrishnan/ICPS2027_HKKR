FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_degC    : REAL;   (* scaled temperature in degrees C *)
  sensor_fault : BOOL;   (* raw value outside valid 0..1023 span *)
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  SPAN_DEGC  : REAL := 200.0;
  TRIP_DEGC  : REAL := 150.0;
END_VAR

  (* Fail-safe: a reading outside the transmitter's valid range is treated as a fault *)
  sensor_fault := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

  (* Linear scaling done in REAL so the INT range cannot overflow:
     0 counts = 0 C, 1023 counts = 200 C *)
  temp_degC := INT_TO_REAL(temp_raw) * SPAN_DEGC / INT_TO_REAL(RAW_MAX);

  (* Trip whenever the temperature exceeds 150 C (about 767.25 counts),
     or whenever the sensor signal is invalid *)
  heater_trip := (temp_degC > TRIP_DEGC) OR sensor_fault;

END_FUNCTION_BLOCK
