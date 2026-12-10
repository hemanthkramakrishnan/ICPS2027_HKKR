FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  level_pct : REAL;               (* level in percent of full scale *)
END_VAR
VAR CONSTANT
  RAW_MIN       : REAL := 0.0;    (* raw counts at empty *)
  RAW_MAX       : REAL := 1023.0; (* raw counts at full  *)
  HIGH_LIMIT_PCT : REAL := 80.0;  (* high-level alarm threshold, % of full scale *)
END_VAR

  (* Linear scaling: raw counts -> percent of full scale *)
  level_pct := (INT_TO_REAL(level_raw) - RAW_MIN) * 100.0 / (RAW_MAX - RAW_MIN);

  (* Clamp to the valid 0..100 % range to guard against out-of-span raw values *)
  IF level_pct < 0.0 THEN
    level_pct := 0.0;
  ELSIF level_pct > 100.0 THEN
    level_pct := 100.0;
  END_IF;

  (* High-level alarm: on at or above 80 % of full scale, otherwise off *)
  high_alarm := level_pct >= HIGH_LIMIT_PCT;

END_FUNCTION_BLOCK
