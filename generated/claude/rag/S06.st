FUNCTION_BLOCK RedundantLevel
VAR_INPUT
  a_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  b_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
  disagree_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MAX        : REAL := 1023.0;  (* counts at 100 % *)
  HIGH_LIMIT     : REAL := 90.0;    (* % level, alarm at or above *)
  DISAGREE_LIMIT : REAL := 5.0;     (* % of full scale, alarm when exceeded *)
END_VAR
VAR
  a_pct   : REAL;  (* LT-A level in % *)
  b_pct   : REAL;  (* LT-B level in % *)
  avg_pct : REAL;  (* averaged tank level in % *)
  diff_pct: REAL;  (* absolute difference in % of full scale *)
END_VAR

(* Scale raw counts to percent. Convert to REAL first to avoid INT overflow. *)
a_pct := INT_TO_REAL(a_raw) * 100.0 / RAW_MAX;
b_pct := INT_TO_REAL(b_raw) * 100.0 / RAW_MAX;

(* Averaged tank level *)
avg_pct := (a_pct + b_pct) * 0.5;

(* Difference between transmitters in % of full scale *)
diff_pct := ABS(a_pct - b_pct);

(* High level alarm: average at or above 90 % *)
high_alarm := avg_pct >= HIGH_LIMIT;

(* Disagreement alarm: readings differ by more than 5 % of full scale *)
disagree_alarm := diff_pct > DISAGREE_LIMIT;

END_FUNCTION_BLOCK
