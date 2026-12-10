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
  a_d      : DINT;   (* raw A widened to avoid overflow *)
  b_d      : DINT;   (* raw B widened to avoid overflow *)
  sum_d    : DINT;   (* a + b in counts *)
  diff_d   : DINT;   (* |a - b| in counts *)
  level_pct : REAL;  (* averaged level, % (diagnostic) *)
  diff_pct  : REAL;  (* disagreement, % of full scale (diagnostic) *)
END_VAR
VAR CONSTANT
  FULL_SCALE   : DINT := 1023;  (* counts at 100 % *)
  HIGH_PCT     : DINT := 90;    (* high alarm limit, % *)
  DISAGREE_PCT : DINT := 5;     (* disagreement limit, % of full scale *)
END_VAR

(* Widen to DINT so the scaled comparisons cannot overflow *)
a_d := INT_TO_DINT(a_raw);
b_d := INT_TO_DINT(b_raw);

sum_d  := a_d + b_d;
diff_d := ABS(a_d - b_d);

(* High alarm: average >= 90 %
   ((a+b)/2) / 1023 * 100 >= 90   <=>   (a+b) * 100 >= 90 * 2 * 1023
   Exact integer arithmetic avoids REAL rounding at the limit. *)
high_alarm := (sum_d * 100) >= (HIGH_PCT * 2 * FULL_SCALE);

(* Disagreement alarm: |a-b| > 5 % of full scale
   |a-b| / 1023 * 100 > 5   <=>   |a-b| * 100 > 5 * 1023 *)
disagree_alarm := (diff_d * 100) > (DISAGREE_PCT * FULL_SCALE);

(* Engineering values for diagnostics / HMI *)
level_pct := DINT_TO_REAL(sum_d) * 50.0 / DINT_TO_REAL(FULL_SCALE);
diff_pct  := DINT_TO_REAL(diff_d) * 100.0 / DINT_TO_REAL(FULL_SCALE);

END_FUNCTION_BLOCK
