FUNCTION_BLOCK TankHighAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  raw_clamped : INT;
  level_pct   : REAL;
END_VAR
VAR CONSTANT
  RAW_MIN        : INT  := 0;      (* counts at empty *)
  RAW_MAX        : INT  := 1023;   (* counts at full *)
  HIGH_LIMIT_PCT : REAL := 80.0;   (* high-level alarm limit, % of full scale *)
END_VAR

(* T-101 high-level alarm
   - Clamp raw input to the valid transmitter span
   - Scale linearly to percent of full scale
   - Alarm ON when level >= 80 %, otherwise OFF *)

(* clamp raw value into valid range *)
raw_clamped := level_raw;
IF raw_clamped < RAW_MIN THEN
  raw_clamped := RAW_MIN;
ELSIF raw_clamped > RAW_MAX THEN
  raw_clamped := RAW_MAX;
END_IF;

(* linear conversion to percent of full scale *)
level_pct := INT_TO_REAL(raw_clamped - RAW_MIN) * 100.0
             / INT_TO_REAL(RAW_MAX - RAW_MIN);

(* high-level alarm: at or above 80 % *)
high_alarm := level_pct >= HIGH_LIMIT_PCT;

END_FUNCTION_BLOCK
