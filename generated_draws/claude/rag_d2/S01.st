FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  raw_clamped : INT;          (* raw value limited to the valid span *)
  level_pct   : REAL;         (* level in percent of full scale *)
END_VAR
VAR CONSTANT
  RAW_MIN       : INT  := 0;      (* counts at empty *)
  RAW_MAX       : INT  := 1023;   (* counts at full *)
  HIGH_LIMIT_PCT : REAL := 80.0;  (* high alarm threshold in % of full scale *)
END_VAR

(* Limit the raw reading to the transmitter span *)
raw_clamped := LIMIT(RAW_MIN, level_raw, RAW_MAX);

(* Linear conversion of raw counts to percent of full scale *)
level_pct := INT_TO_REAL(raw_clamped - RAW_MIN) * 100.0
             / INT_TO_REAL(RAW_MAX - RAW_MIN);

(* High-level alarm: on at or above 80 % of full scale, otherwise off *)
high_alarm := level_pct >= HIGH_LIMIT_PCT;

END_FUNCTION_BLOCK
