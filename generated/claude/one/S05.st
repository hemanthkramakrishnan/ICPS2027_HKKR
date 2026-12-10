FUNCTION_BLOCK PressureDeviation
VAR_INPUT
  pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  dev_alarm : BOOL;
END_VAR
VAR CONSTANT
  DEV_LIMIT : DINT := 50;  (* allowed deviation in raw counts *)
END_VAR
VAR
  deviation : DINT;
END_VAR
  (* PV and SP share the same span, so they are compared directly in counts.
     Use DINT for the difference so out-of-range inputs cannot overflow INT. *)
  deviation := INT_TO_DINT(pv_raw) - INT_TO_DINT(sp_raw);

  dev_alarm := ABS(deviation) > DEV_LIMIT;
END_FUNCTION_BLOCK
