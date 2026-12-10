FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  buf     : ARRAY[0..3] OF INT;  (* ring buffer of the last four samples *)
  idx     : INT := 0;            (* next write position *)
  count   : INT := 0;            (* number of valid samples, max 4 *)
  sum     : DINT := 0;           (* sum of valid samples *)
  sample  : INT;
  i       : INT;
END_VAR

(* Clamp the raw input to the valid span 0..1023 *)
sample := LIMIT(0, level_raw, 1023);

(* Store the sample in the ring buffer *)
buf[idx] := sample;
idx := idx + 1;
IF idx > 3 THEN
  idx := 0;
END_IF;
IF count < 4 THEN
  count := count + 1;
END_IF;

(* Sum the valid samples. Until four samples exist, average only those available. *)
sum := 0;
FOR i := 0 TO 3 DO
  IF i < count THEN
    sum := sum + INT_TO_DINT(buf[i]);
  END_IF;
END_FOR;

(* Alarm when average >= 75 % of full scale (1023 counts).
   avg = sum / count; percent = avg * 100 / 1023.
   avg * 100 / 1023 >= 75  <=>  sum * 100 >= 76725 * count.
   Exact integer comparison avoids rounding error at the threshold. *)
high_alarm := (sum * 100) >= (DINT#76725 * INT_TO_DINT(count));

END_FUNCTION_BLOCK
