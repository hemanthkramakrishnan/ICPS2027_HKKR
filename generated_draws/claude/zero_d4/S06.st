FUNCTION_BLOCK RedundantLevel
VAR_INPUT
  a_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  b_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
  disagree_alarm : BOOL;
END_VAR
VAR
  a_pct     : REAL;   (* LT-A level in % of full scale *)
  b_pct     : REAL;   (* LT-B level in % of full scale *)
  avg_pct   : REAL;   (* averaged tank level in % *)
  diff_pct  : REAL;   (* absolute difference between transmitters in % *)
  a_clamped : INT;
  b_clamped : INT;
END_VAR
VAR CONSTANT
  RAW_MIN        : INT  := 0;
  RAW_MAX        : INT  := 1023;
  SPAN_PCT       : REAL := 100.0;
  HIGH_LIMIT_PCT : REAL := 90.0;   (* high alarm at or above this level *)
  DISAGREE_PCT   : REAL := 5.0;    (* disagreement alarm above this difference *)
END_VAR

(* Clamp raw counts to the valid transmitter range *)
a_clamped := a_raw;
IF a_clamped < RAW_MIN THEN
  a_clamped := RAW_MIN;
ELSIF a_clamped > RAW_MAX THEN
  a_clamped := RAW_MAX;
END_IF;

b_clamped := b_raw;
IF b_clamped < RAW_MIN THEN
  b_clamped := RAW_MIN;
ELSIF b_clamped > RAW_MAX THEN
  b_clamped := RAW_MAX;
END_IF;

(* Scale raw counts 0..1023 linearly to 0..100 % (REAL math, no integer truncation) *)
a_pct := INT_TO_REAL(a_clamped - RAW_MIN) * SPAN_PCT / INT_TO_REAL(RAW_MAX - RAW_MIN);
b_pct := INT_TO_REAL(b_clamped - RAW_MIN) * SPAN_PCT / INT_TO_REAL(RAW_MAX - RAW_MIN);

(* Tank level = average of the two transmitters *)
avg_pct := (a_pct + b_pct) / 2.0;

(* Absolute difference between the two readings, in % of full scale *)
diff_pct := ABS(a_pct - b_pct);

(* Alarms *)
high_alarm     := avg_pct >= HIGH_LIMIT_PCT;
disagree_alarm := diff_pct > DISAGREE_PCT;

END_FUNCTION_BLOCK
