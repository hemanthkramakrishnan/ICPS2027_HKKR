(* S06 - Redundant level sensors
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Two level transmitters, LT-A and LT-B, measure the same tank, each reporting raw counts 0 to
   1023 for 0 to 100%. Use the average of the two as the tank level. Raise the high alarm when the
   average level is at or above 90%. Raise the disagreement alarm when the two readings differ by
   more than 5% of full scale.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 10 min
*)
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
  raw_min : INT := 0;
  raw_max : INT := 1023;
  high_alm_pct : REAL := 90.0;
  disagree_alm_pct : REAL := 5.0;
END_VAR
VAR
  level_a_pct : REAL;
  level_b_pct : REAL;
  level_avg_pct : REAL;
END_VAR

level_a_pct := INT_TO_REAL(a_raw - raw_min) / INT_TO_REAL(raw_max - raw_min) * 100.0;
level_b_pct := INT_TO_REAL(b_raw - raw_min) / INT_TO_REAL(raw_max - raw_min) * 100.0;
level_avg_pct := (level_a_pct + level_b_pct) / 2.0;

high_alarm := (level_avg_pct >= high_alm_pct);

disagree_alarm := (ABS(level_a_pct - level_b_pct) > disagree_alm_pct);

END_FUNCTION_BLOCK
