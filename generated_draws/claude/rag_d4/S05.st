FUNCTION_BLOCK PressureDeviation
(*
  Header pressure deviation alarm.
  pv_raw and sp_raw are both raw counts 0..1023 over the same linear span,
  so they can be compared directly in counts without scaling.
  dev_alarm is TRUE when |pv - sp| > 50 counts (either direction).
  Called once per scan (100 ms).
*)
VAR_INPUT
  pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  dev_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN     : INT := 0;
  RAW_MAX     : INT := 1023;
  DEV_LIMIT   : DINT := 50;   (* allowed deviation in counts *)
END_VAR
VAR
  pv_c  : INT;    (* clamped process value *)
  sp_c  : INT;    (* clamped setpoint *)
  diff  : DINT;   (* signed deviation, wide type to avoid overflow *)
END_VAR

(* Clamp inputs to the valid raw range for robustness *)
pv_c := LIMIT(RAW_MIN, pv_raw, RAW_MAX);
sp_c := LIMIT(RAW_MIN, sp_raw, RAW_MAX);

(* Deviation computed in DINT so subtraction cannot overflow *)
diff := INT_TO_DINT(pv_c) - INT_TO_DINT(sp_c);

(* Alarm when deviation exceeds limit in either direction *)
dev_alarm := ABS(diff) > DEV_LIMIT;

END_FUNCTION_BLOCK
