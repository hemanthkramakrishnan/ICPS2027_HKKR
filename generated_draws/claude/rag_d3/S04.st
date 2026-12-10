FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_C       : REAL;   (* scaled reactor temperature in deg C *)
  signal_fault : BOOL;   (* raw value outside valid 0..1023 range *)
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  TEMP_SPAN  : REAL := 200.0;   (* deg C at RAW_MAX *)
  TRIP_LIMIT : REAL := 150.0;   (* deg C *)
END_VAR

(* Linear scaling 0..1023 counts -> 0..200 deg C.
   Done in REAL to avoid INT overflow (1023 * 200 > 32767). *)
temp_C := INT_TO_REAL(temp_raw) * TEMP_SPAN / INT_TO_REAL(RAW_MAX);

(* Fail-safe: a raw value outside the transmitter range indicates a
   sensor or wiring fault (or an over-range reading), so the temperature
   cannot be trusted and the heater is tripped. *)
signal_fault := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

(* Trip whenever the temperature exceeds 150 deg C (raw >= 768),
   or when the signal is invalid. *)
heater_trip := (temp_C > TRIP_LIMIT) OR signal_fault;

END_FUNCTION_BLOCK
