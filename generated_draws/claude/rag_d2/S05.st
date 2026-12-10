FUNCTION_BLOCK PressureDeviation
VAR_INPUT
  pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  dev_alarm : BOOL;
END_VAR
VAR CONSTANT
  DEV_LIMIT : DINT := 50;   (* allowed deviation in raw counts *)
END_VAR
VAR
  diff : DINT;              (* signed deviation pv - sp, in counts *)
END_VAR

(* Both signals share the same span (0-1023 counts), so they can be
   compared directly in raw counts without scaling.
   The difference is computed in DINT so that it cannot overflow,
   even if an input is ever outside its normal range. *)
diff := INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw);

(* Alarm when the deviation exceeds 50 counts in either direction
   (equivalent to OSCAT DIFFER: ABS(in1 - in2) > X) *)
dev_alarm := ABS(diff) > DEV_LIMIT;

END_FUNCTION_BLOCK
