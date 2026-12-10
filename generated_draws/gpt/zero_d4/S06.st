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
    sum_raw  : DINT;
    diff_raw : DINT;
END_VAR

sum_raw := INT_TO_DINT(a_raw) + INT_TO_DINT(b_raw);
diff_raw := ABS(INT_TO_DINT(a_raw) - INT_TO_DINT(b_raw));

(* Average >= 90%: sum_raw * 100 >= 2 * 1023 * 90.
   DINT arithmetic avoids overflow and division rounding. *)
high_alarm := (sum_raw * DINT#100) >= DINT#184140;

(* Difference > 5% of full scale: diff_raw * 100 > 1023 * 5. *)
disagree_alarm := (diff_raw * DINT#100) > DINT#5115;

END_FUNCTION_BLOCK
