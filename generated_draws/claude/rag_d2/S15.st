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
  count   : INT := 0;            (* number of valid samples (0..4) *)
  sum     : DINT := 0;           (* running sum of buffered samples *)
  sample  : INT;
END_VAR

(* clamp the raw input to the valid span 0..1023 *)
sample := LIMIT(0, level_raw, 1023);

(* update the running sum: remove the oldest sample once the buffer is full *)
IF count >= 4 THEN
  sum := sum - INT_TO_DINT(buf[idx]);
ELSE
  count := count + 1;
END_IF;

buf[idx] := sample;
sum := sum + INT_TO_DINT(sample);
idx := (idx + 1) MOD 4;

(* averaged level in percent = (sum / count) * 100 / 1023
   alarm when that is >= 75 %
   <=> sum * 100 >= 75 * 1023 * count
   <=> sum * 4   >= 3069 * count   (exact integer comparison, no rounding errors) *)
IF count > 0 THEN
  high_alarm := (sum * 4) >= (DINT#3069 * INT_TO_DINT(count));
ELSE
  high_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
