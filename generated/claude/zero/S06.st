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
  a_d     : DINT;   (* LT-A counts, widened to avoid overflow *)
  b_d     : DINT;   (* LT-B counts, widened to avoid overflow *)
  sum_d   : DINT;   (* a + b *)
  diff_d  : DINT;   (* |a - b| *)
END_VAR
VAR CONSTANT
  FULL_SCALE   : DINT := 1023;  (* counts at 100 % *)
  HIGH_PCT     : DINT := 90;    (* high alarm threshold, % *)
  DISAGREE_PCT : DINT := 5;     (* disagreement limit, % of full scale *)
END_VAR

(* Widen inputs to DINT so intermediate products cannot overflow *)
a_d := INT_TO_DINT(a_raw);
b_d := INT_TO_DINT(b_raw);

sum_d := a_d + b_d;

diff_d := a_d - b_d;
IF diff_d < 0 THEN
  diff_d := -diff_d;
END_IF;

(* High alarm: average level >= 90 %
   avg% = ((a+b)/2) * 100 / 1023 >= 90
   <=> (a+b) * 100 >= 90 * 2 * 1023
   Exact integer arithmetic, no floating-point boundary error. *)
high_alarm := (sum_d * 100) >= (HIGH_PCT * 2 * FULL_SCALE);

(* Disagreement alarm: |A% - B%| > 5 % of full scale
   |a-b| * 100 / 1023 > 5
   <=> |a-b| * 100 > 5 * 1023 *)
disagree_alarm := (diff_d * 100) > (DISAGREE_PCT * FULL_SCALE);

END_FUNCTION_BLOCK
