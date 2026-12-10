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
  a_pct   : REAL;   (* LT-A level in % of full scale *)
  b_pct   : REAL;   (* LT-B level in % of full scale *)
  avg_pct : REAL;   (* averaged tank level in % *)
END_VAR
VAR CONSTANT
  RAW_SPAN      : REAL := 1023.0;  (* raw counts for 100 % *)
  HIGH_LIMIT    : REAL := 90.0;    (* % - high alarm at or above *)
  DISAGREE_LIM  : REAL := 5.0;     (* % of full scale - alarm when difference exceeds *)
END_VAR

  (* Scale raw counts linearly to percent of full scale *)
  a_pct := INT_TO_REAL(a_raw) * 100.0 / RAW_SPAN;
  b_pct := INT_TO_REAL(b_raw) * 100.0 / RAW_SPAN;

  (* Tank level is the average of both transmitters *)
  avg_pct := (a_pct + b_pct) / 2.0;

  (* High level alarm: average at or above 90 % *)
  high_alarm := avg_pct >= HIGH_LIMIT;

  (* Disagreement alarm: readings differ by more than 5 % of full scale *)
  disagree_alarm := ABS(a_pct - b_pct) > DISAGREE_LIM;

END_FUNCTION_BLOCK
