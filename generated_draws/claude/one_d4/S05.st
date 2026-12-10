FUNCTION_BLOCK PressureDeviation
VAR_INPUT
  pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  dev_alarm : BOOL;
END_VAR
VAR
  diff : DINT;   (* computed in DINT to avoid INT overflow on bad inputs *)
END_VAR

  (* Both signals share the same raw span, so compare counts directly *)
  diff := INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw);

  (* Alarm when deviation exceeds 50 counts in either direction *)
  dev_alarm := ABS(diff) > 50;

END_FUNCTION_BLOCK
