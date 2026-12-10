FUNCTION_BLOCK PressureDeviation
VAR_INPUT
  pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  dev_alarm : BOOL;
END_VAR
VAR
  diff : DINT;  (* computed in DINT to rule out any INT overflow *)
END_VAR
VAR CONSTANT
  DEV_LIMIT : DINT := 50;  (* allowed deviation in raw counts *)
END_VAR

  (* Both signals share the same raw span, so they can be compared directly *)
  diff := INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw);

  (* Alarm when deviation exceeds the limit in either direction *)
  dev_alarm := ABS(diff) > DEV_LIMIT;

END_FUNCTION_BLOCK
