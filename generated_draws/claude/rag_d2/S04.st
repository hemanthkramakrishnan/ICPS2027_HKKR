FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN      : INT  := 0;
  RAW_MAX      : INT  := 1023;
  SPAN_DEG_C   : REAL := 200.0;
  TRIP_LIMIT_C : REAL := 150.0;
END_VAR
VAR
  temp_c       : REAL;   (* scaled temperature in deg C *)
  signal_fault : BOOL;   (* raw value outside valid transmitter range *)
END_VAR

(* Scale raw counts to engineering units using REAL math.
   INT math would overflow, e.g. 1023 * 200 > 32767. *)
temp_c := INT_TO_REAL(temp_raw) * SPAN_DEG_C / INT_TO_REAL(RAW_MAX);

(* Plausibility check: a value outside 0..1023 indicates a transmitter or
   wiring fault. Above-range values also imply temperature over 200 C. *)
signal_fault := (temp_raw < RAW_MIN) OR (temp_raw > RAW_MAX);

(* Trip whenever the temperature exceeds 150 C. Also trip (fail-safe)
   on an invalid signal, because the true temperature is unknown. *)
heater_trip := (temp_c > TRIP_LIMIT_C) OR signal_fault;

END_FUNCTION_BLOCK
