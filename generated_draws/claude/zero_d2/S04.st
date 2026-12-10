FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR CONSTANT
  RAW_MAX     : REAL := 1023.0;  (* full-scale raw counts *)
  TEMP_SPAN   : REAL := 200.0;   (* degrees C at full scale *)
  TRIP_LIMIT  : REAL := 150.0;   (* trip when temperature exceeds this *)
END_VAR
VAR
  temp_degC   : REAL;            (* scaled temperature *)
  sensor_fault: BOOL;            (* raw value outside valid range *)
END_VAR

(* Scale in REAL to avoid INT overflow (1023 * 200 > 32767) *)
temp_degC := INT_TO_REAL(temp_raw) * TEMP_SPAN / RAW_MAX;

(* Fail-safe: a reading outside the transmitter's valid range is treated as a fault *)
sensor_fault := (temp_raw < 0) OR (temp_raw > 1023);

(* Trip heater whenever temperature exceeds 150 C, or the signal is invalid *)
heater_trip := (temp_degC > TRIP_LIMIT) OR sensor_fault;

END_FUNCTION_BLOCK
