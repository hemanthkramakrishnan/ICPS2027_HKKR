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
  RAW_MIN       : REAL := 0.0;     (* counts at empty *)
  RAW_MAX       : REAL := 1023.0;  (* counts at full  *)
  HIGH_LIMIT_PCT : REAL := 80.0;   (* high-level alarm threshold, % FS *)
END_VAR

(* Linear scaling of raw counts to percent of full scale *)
level_pct := (INT_TO_REAL(level_raw) - RAW_MIN) * 100.0 / (RAW_MAX - RAW_MIN);

(* High-level alarm: ON at or above 80 % FS, otherwise OFF.
   80 % of 1023 = 818.4 counts, so raw >= 819 sets the alarm.
   Over-range readings (>1023) also give an alarm, and under-range
   readings (<0) do not. *)
high_alarm := level_pct >= HIGH_LIMIT_PCT;

END_FUNCTION_BLOCK
