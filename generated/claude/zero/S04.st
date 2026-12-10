FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_C       : REAL;   (* scaled temperature, degrees C *)
  sensor_fault : BOOL;   (* raw value outside the valid transmitter range *)
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  SPAN_C     : REAL := 200.0;
  TRIP_LIMIT : REAL := 150.0;
END_VAR

(* Scale in REAL to avoid INT overflow (1023 * 200 > 32767). *)
temp_C := INT_TO_REAL(temp_raw) * SPAN_C / INT_TO_REAL(RAW_MAX);

(* Fail-safe: an out-of-range raw value means the measurement cannot be
   trusted (broken wire, transmitter fault), so the heater is tripped. *)
sensor_fault := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

(* Trip whenever temperature exceeds 150 C (raw > 767.25 counts)
   or the sensor signal is invalid. *)
heater_trip := (temp_C > TRIP_LIMIT) OR sensor_fault;

END_FUNCTION_BLOCK
