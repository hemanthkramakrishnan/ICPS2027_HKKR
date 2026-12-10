FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  level_pct : REAL;  (* level in percent of full scale *)
END_VAR
VAR CONSTANT
  RAW_EMPTY     : REAL := 0.0;
  RAW_FULL      : REAL := 1023.0;
  HIGH_LIMIT_PCT : REAL := 80.0;
END_VAR

(* Convert raw counts to percent of full scale using REAL arithmetic.
   This avoids integer overflow and truncation. *)
level_pct := (INT_TO_REAL(level_raw) - RAW_EMPTY) * 100.0 / (RAW_FULL - RAW_EMPTY);

(* Clamp to the physical span. A raw value past either end of the
   range still gives a sensible alarm state. *)
IF level_pct < 0.0 THEN
  level_pct := 0.0;
ELSIF level_pct > 100.0 THEN
  level_pct := 100.0;
END_IF;

(* The high-level alarm is on whenever the level is at or above 80 % of full scale. *)
high_alarm := (level_pct >= HIGH_LIMIT_PCT);

END_FUNCTION_BLOCK
