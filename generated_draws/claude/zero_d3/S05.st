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
  diff : DINT;
END_VAR

(* PV and SP share the same raw span, so the difference can be taken
   directly in counts. DINT arithmetic is used so that out-of-range
   inputs cannot overflow the subtraction. *)
diff := INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw);

(* Alarm when the deviation exceeds the limit in either direction *)
dev_alarm := ABS(diff) > DEV_LIMIT;

END_FUNCTION_BLOCK
