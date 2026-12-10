FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN     : INT  := 0;
  RAW_MAX     : INT  := 1023;
  TEMP_SPAN   : REAL := 200.0;   (* degrees C at RAW_MAX *)
  TRIP_LIMIT  : REAL := 150.0;   (* degrees C *)
END_VAR
VAR
  temp_c      : REAL;            (* scaled temperature in degrees C *)
  signal_bad  : BOOL;            (* raw value outside valid range *)
END_VAR

(* Linear scaling: 0..1023 counts -> 0..200 degC.
   REAL arithmetic is used to avoid INT overflow (1023 * 200 > 32767). *)
temp_c := INT_TO_REAL(temp_raw) * TEMP_SPAN / INT_TO_REAL(RAW_MAX);

(* Fail-safe: a raw value outside the transmitter range indicates a
   sensor/wiring fault. The real temperature is then unknown, so the
   heater is tripped. *)
signal_bad := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

(* Trip whenever temperature exceeds 150 degC (raw > 767.25 counts),
   or when the measurement is invalid. Evaluated every scan. *)
heater_trip := (temp_c > TRIP_LIMIT) OR signal_bad;

END_FUNCTION_BLOCK
