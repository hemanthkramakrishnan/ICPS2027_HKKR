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
  diff : DINT;              (* signed deviation, widened to avoid INT overflow *)
END_VAR

(* Both signals share the same raw scale and span, so the deviation
   can be computed directly in counts. Widen to DINT before subtracting
   so that out-of-range input values cannot overflow the INT result. *)
diff := INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw);

(* Alarm when the deviation exceeds the limit in either direction *)
dev_alarm := (diff > DEV_LIMIT) OR (diff < -DEV_LIMIT);

END_FUNCTION_BLOCK
