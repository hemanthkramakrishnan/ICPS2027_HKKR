FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  level_pct : REAL;  (* tank level in percent of full scale *)
END_VAR
VAR CONSTANT
  RAW_MIN       : REAL := 0.0;     (* counts at empty *)
  RAW_MAX       : REAL := 1023.0;  (* counts at full  *)
  HIGH_LIMIT_PCT : REAL := 80.0;   (* high-level alarm threshold, % of full scale *)
END_VAR

(* Tank T-101 high-level alarm
   Linear conversion of raw counts (0..1023) to percent of full scale.
   Alarm is ON whenever level >= 80 % of full scale, OFF otherwise.
   Raw values above the span (over-range) are treated as above full and
   therefore keep the alarm ON; negative values read below empty. *)

level_pct := (INT_TO_REAL(level_raw) - RAW_MIN) * 100.0 / (RAW_MAX - RAW_MIN);

high_alarm := level_pct >= HIGH_LIMIT_PCT;

END_FUNCTION_BLOCK
