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
  a_cnt   : DINT;   (* clamped counts LT-A *)
  b_cnt   : DINT;   (* clamped counts LT-B *)
  sum_cnt : DINT;   (* a + b in counts *)
  diff_cnt: DINT;   (* |a - b| in counts *)
END_VAR
VAR CONSTANT
  RAW_MAX      : DINT := 1023;   (* counts at 100 % *)
  HIGH_PCT     : DINT := 90;     (* high alarm threshold, % (>=) *)
  DISAGREE_PCT : DINT := 5;      (* disagreement threshold, % FS (>) *)
END_VAR

(*
  Level % = raw * 100 / 1023 (linear).
  All comparisons are done in exact integer arithmetic (scaled by 100)
  to avoid floating point rounding at the alarm boundaries:

    average >= 90 %   <=>  (a + b) * 100 >= 2 * 90 * 1023
    |A% - B%| > 5 %   <=>  |a - b| * 100 >  5 * 1023
*)

(* clamp inputs to the valid count span *)
a_cnt := INT_TO_DINT(a_raw);
IF a_cnt < 0 THEN
  a_cnt := 0;
ELSIF a_cnt > RAW_MAX THEN
  a_cnt := RAW_MAX;
END_IF;

b_cnt := INT_TO_DINT(b_raw);
IF b_cnt < 0 THEN
  b_cnt := 0;
ELSIF b_cnt > RAW_MAX THEN
  b_cnt := RAW_MAX;
END_IF;

(* high alarm on the average of both transmitters *)
sum_cnt := a_cnt + b_cnt;
high_alarm := (sum_cnt * 100) >= (2 * HIGH_PCT * RAW_MAX);

(* disagreement alarm when readings differ by more than 5 % of full scale *)
diff_cnt := a_cnt - b_cnt;
IF diff_cnt < 0 THEN
  diff_cnt := -diff_cnt;
END_IF;
disagree_alarm := (diff_cnt * 100) > (DISAGREE_PCT * RAW_MAX);

END_FUNCTION_BLOCK
