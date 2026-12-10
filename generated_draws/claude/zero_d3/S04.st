FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_degC   : REAL;            (* scaled temperature, deg C *)
  sensor_ok   : BOOL;            (* raw value within valid transmitter range *)
END_VAR
VAR CONSTANT
  RAW_MIN     : INT  := 0;
  RAW_MAX     : INT  := 1023;
  SPAN_DEGC   : REAL := 200.0;
  TRIP_DEGC   : REAL := 150.0;
END_VAR

(* Validate raw signal - out-of-range counts indicate a transmitter/wiring fault *)
sensor_ok := (temp_raw >= RAW_MIN) AND (temp_raw <= RAW_MAX);

IF sensor_ok THEN
  (* Linear scaling done in REAL to avoid INT overflow (1023 * 200 > 32767) *)
  temp_degC := INT_TO_REAL(temp_raw) * SPAN_DEGC / INT_TO_REAL(RAW_MAX);

  (* Trip whenever temperature exceeds 150 C *)
  heater_trip := temp_degC > TRIP_DEGC;
ELSE
  (* Fail-safe: invalid measurement -> trip the heater *)
  temp_degC   := 0.0;
  heater_trip := TRUE;
END_IF;

END_FUNCTION_BLOCK
