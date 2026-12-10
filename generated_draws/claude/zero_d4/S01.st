FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN        : INT  := 0;      (* raw count at empty *)
  RAW_MAX        : INT  := 1023;   (* raw count at full *)
  HIGH_LIMIT_PCT : REAL := 80.0;   (* high-level alarm threshold, % of full scale *)
END_VAR
VAR
  raw_clamped : INT;
  level_pct   : REAL;              (* tank level, % of full scale *)
END_VAR

(* Clamp raw value to the valid transmitter span *)
IF level_raw < RAW_MIN THEN
  raw_clamped := RAW_MIN;
ELSIF level_raw > RAW_MAX THEN
  raw_clamped := RAW_MAX;
ELSE
  raw_clamped := level_raw;
END_IF;

(* Linear scaling: raw counts -> percent of full scale *)
level_pct := INT_TO_REAL(raw_clamped - RAW_MIN) * 100.0
             / INT_TO_REAL(RAW_MAX - RAW_MIN);

(* High-level alarm: on at or above 80 % of full scale, otherwise off *)
high_alarm := (level_pct >= HIGH_LIMIT_PCT);

END_FUNCTION_BLOCK
