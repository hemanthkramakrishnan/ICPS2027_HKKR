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
  pv_c  : DINT;
  sp_c  : DINT;
  diff  : DINT;
END_VAR

(* Both signals share the same raw span, so they can be compared directly
   in counts without scaling. Work in DINT to avoid any INT overflow. *)
pv_c := INT_TO_DINT(pv_raw);
sp_c := INT_TO_DINT(sp_raw);

(* Clamp to the valid raw range 0..1023 *)
pv_c := LIMIT(0, pv_c, 1023);
sp_c := LIMIT(0, sp_c, 1023);

diff := pv_c - sp_c;

(* Alarm when |PV - SP| > 50 counts, in either direction *)
dev_alarm := ABS(diff) > DEV_LIMIT;

END_FUNCTION_BLOCK
