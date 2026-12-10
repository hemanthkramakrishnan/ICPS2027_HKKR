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
  diff : DINT;              (* signed deviation, computed in DINT to avoid INT overflow *)
END_VAR

(* Both signals share the same raw span (0-1023), so the deviation can be
   evaluated directly in counts without scaling.
   Subtraction is done in DINT so that out-of-range or faulty raw values
   cannot cause an INT overflow. *)
diff := INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw);

(* Alarm when |PV - SP| > 50 counts, in either direction *)
dev_alarm := ABS(diff) > DEV_LIMIT;

END_FUNCTION_BLOCK
