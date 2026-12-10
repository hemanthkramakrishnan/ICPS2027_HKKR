FUNCTION_BLOCK RedundantLevel
VAR_INPUT
  a_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  b_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
  disagree_alarm : BOOL;
END_VAR

  (* 90% of full scale average:
     average raw >= 0.90 * 1023 = 920.7
     therefore sum >= 1841.4, i.e. integer sum >= 1842 *)
  high_alarm := (a_raw + b_raw) >= 1842;

  (* More than 5% of full scale disagreement:
     5% of 1023 = 51.15 counts, therefore > 51 counts *)
  disagree_alarm := (a_raw > b_raw + 51) OR (b_raw > a_raw + 51);

END_FUNCTION_BLOCK
