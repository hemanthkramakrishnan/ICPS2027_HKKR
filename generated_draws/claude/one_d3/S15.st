FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  buf      : ARRAY[0..3] OF INT;  (* ring buffer of the last four samples *)
  idx      : INT := 0;            (* next write position *)
  count    : INT := 0;            (* number of valid samples (0..4) *)
  sample   : INT;
  sum      : DINT;
  i        : INT;
  avg_pct  : REAL;                (* averaged level in % (diagnostic) *)
END_VAR

(* Clamp raw input to the valid span *)
sample := level_raw;
IF sample < 0 THEN
  sample := 0;
ELSIF sample > 1023 THEN
  sample := 1023;
END_IF;

(* Store one sample per scan in the ring buffer *)
buf[idx] := sample;
idx := idx + 1;
IF idx > 3 THEN
  idx := 0;
END_IF;
IF count < 4 THEN
  count := count + 1;
END_IF;

(* Sum the valid samples *)
sum := 0;
FOR i := 0 TO count - 1 DO
  sum := sum + INT_TO_DINT(buf[i]);
END_FOR;

(* Averaged level in percent of full scale (for diagnostics) *)
avg_pct := DINT_TO_REAL(sum) * 100.0 / (INT_TO_REAL(count) * 1023.0);

(* Alarm when average >= 75 % of full scale.
   Exact integer test: sum/count/1023 >= 0.75  <=>  sum*100 >= 75*1023*count *)
high_alarm := (sum * 100) >= (DINT#76725 * INT_TO_DINT(count));

END_FUNCTION_BLOCK
