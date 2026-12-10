(* S04 - Over-temperature trip
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   The reactor temperature transmitter reports raw counts 0 to 1023 for 0 to 200 degrees C,
   linear. Trip the heater (heater_trip on) whenever the temperature exceeds 150 degrees C.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 8 min
*)
FUNCTION_BLOCK OverTempTrip
VAR_INPUT
  temp_raw : INT;  (* raw counts 0-1023 for 0-200 C *)
END_VAR
VAR_OUTPUT
  heater_trip : BOOL;
END_VAR
VAR CONSTANT
  raw_min : INT := 0;
  raw_max : INT := 1023;
  engg_min : REAL := 0.0;
  engg_max : REAL := 200.0;
  trip_temp : REAL := 150.0;
END_VAR
VAR
  temp_degC : REAL;
  signal_bad : BOOL;
END_VAR

signal_bad := (temp_raw < raw_min) OR (temp_raw > RAW_MAX);
temp_degC := (INT_TO_REAL(temp_raw - raw_min) / INT_TO_REAL(raw_max - raw_min)) * (engg_max - engg_min) + engg_min;
heater_trip := signal_bad OR temp_degC > trip_temp;

END_FUNCTION_BLOCK
