FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR
  temp_degC   : REAL;     (* scaled temperature in degrees C *)
  raw_invalid : BOOL;     (* raw value outside 0..1023 -> sensor/wiring fault *)
END_VAR
VAR CONSTANT
  RAW_MIN     : INT  := 0;
  RAW_MAX     : INT  := 1023;
  TEMP_SPAN   : REAL := 200.0;   (* degrees C at RAW_MAX *)
  TRIP_LIMIT  : REAL := 150.0;   (* degrees C *)
END_VAR

(* Validate raw signal range *)
raw_invalid := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

(* Linear scaling 0..1023 counts -> 0..200 C, done in REAL to avoid INT overflow *)
temp_degC := INT_TO_REAL(temp_raw) * TEMP_SPAN / INT_TO_REAL(RAW_MAX);

(* Trip heater when temperature exceeds limit.
   Fail-safe: also trip on an out-of-range (invalid) transmitter signal. *)
heater_trip := (temp_degC > TRIP_LIMIT) OR raw_invalid;

END_FUNCTION_BLOCK
