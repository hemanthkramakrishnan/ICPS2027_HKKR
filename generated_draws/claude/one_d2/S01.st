FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN        : REAL := 0.0;     (* counts at empty *)
  RAW_MAX        : REAL := 1023.0;  (* counts at full  *)
  HIGH_LIMIT_PCT : REAL := 80.0;    (* alarm threshold, % of full scale *)
END_VAR
VAR
  raw_clamped : REAL;
  level_pct   : REAL;  (* level in percent of full scale *)
END_VAR

  (* Limit the raw reading to the valid transmitter span *)
  raw_clamped := INT_TO_REAL(level_raw);
  IF raw_clamped < RAW_MIN THEN
    raw_clamped := RAW_MIN;
  ELSIF raw_clamped > RAW_MAX THEN
    raw_clamped := RAW_MAX;
  END_IF;

  (* Linear scaling: raw counts -> percent of full scale *)
  level_pct := (raw_clamped - RAW_MIN) * 100.0 / (RAW_MAX - RAW_MIN);

  (* High-level alarm: on at or above 80 %, otherwise off *)
  high_alarm := level_pct >= HIGH_LIMIT_PCT;

END_FUNCTION_BLOCK
