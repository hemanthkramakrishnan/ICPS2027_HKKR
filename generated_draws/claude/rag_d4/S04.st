FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  TEMP_SPAN  : REAL := 200.0;   (* degrees C at RAW_MAX *)
  TRIP_LIMIT : REAL := 150.0;   (* degrees C *)
END_VAR
VAR
  temp_c       : REAL;          (* scaled temperature, degrees C *)
  sensor_fault : BOOL;          (* raw value outside valid range *)
END_VAR

(* Plausibility check: a value outside 0..1023 indicates a transmitter
   or wiring fault. Treat it as unsafe and trip (fail-safe). *)
sensor_fault := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

(* Linear scaling: 0..1023 counts -> 0..200 degrees C.
   REAL arithmetic avoids INT overflow (1023 * 200 > 32767). *)
temp_c := INT_TO_REAL(temp_raw) * TEMP_SPAN / INT_TO_REAL(RAW_MAX);

(* Trip whenever the temperature exceeds 150 C (about 767.25 counts,
   so raw >= 768 trips) or the signal is invalid. *)
heater_trip := (temp_c > TRIP_LIMIT) OR sensor_fault;

END_FUNCTION_BLOCK
