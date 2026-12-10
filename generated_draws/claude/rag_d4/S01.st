FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  level_pct : REAL;          (* level in percent of full scale *)
END_VAR
VAR CONSTANT
  RAW_MIN    : REAL := 0.0;     (* raw counts at empty *)
  RAW_MAX    : REAL := 1023.0;  (* raw counts at full  *)
  HIGH_LIMIT : REAL := 80.0;    (* high alarm threshold, % of full scale *)
END_VAR

(* Tank T-101 high-level alarm
   Linear scaling of raw counts 0..1023 to 0..100 % of full scale.
   Alarm is ON whenever level >= 80 %, OFF otherwise. *)

(* scale raw counts to percent of full scale *)
level_pct := (INT_TO_REAL(level_raw) - RAW_MIN) * 100.0 / (RAW_MAX - RAW_MIN);

(* clamp to physical span (out-of-range raw values) *)
IF level_pct < 0.0 THEN
  level_pct := 0.0;
ELSIF level_pct > 100.0 THEN
  level_pct := 100.0;
END_IF;

(* high-level alarm: on at or above 80 % *)
high_alarm := level_pct >= HIGH_LIMIT;

END_FUNCTION_BLOCK
