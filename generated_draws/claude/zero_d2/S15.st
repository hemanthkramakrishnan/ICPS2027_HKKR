FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  samples     : ARRAY[0..3] OF INT;  (* ring buffer of last four samples *)
  idx         : INT := 0;            (* next write position *)
  count       : INT := 0;            (* number of valid samples (0..4) *)
  sum         : DINT;
  i           : INT;
  clamped     : INT;
  avg_raw     : REAL;
  avg_pct     : REAL;
END_VAR
VAR CONSTANT
  RAW_MAX     : INT  := 1023;
  ALARM_PCT   : REAL := 75.0;
END_VAR

(* Clamp the raw input to the valid span *)
IF level_raw < 0 THEN
  clamped := 0;
ELSIF level_raw > RAW_MAX THEN
  clamped := RAW_MAX;
ELSE
  clamped := level_raw;
END_IF;

(* Store the new sample in the ring buffer *)
samples[idx] := clamped;
idx := idx + 1;
IF idx > 3 THEN
  idx := 0;
END_IF;
IF count < 4 THEN
  count := count + 1;
END_IF;

(* Average over the valid samples (last four once the buffer is full) *)
sum := 0;
FOR i := 0 TO 3 DO
  IF i < count THEN
    sum := sum + INT_TO_DINT(samples[i]);
  END_IF;
END_FOR;

avg_raw := DINT_TO_REAL(sum) / INT_TO_REAL(count);

(* Scale to percent of full scale *)
avg_pct := avg_raw * 100.0 / INT_TO_REAL(RAW_MAX);

(* High alarm at or above 75 % *)
high_alarm := avg_pct >= ALARM_PCT;

END_FUNCTION_BLOCK
