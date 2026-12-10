FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN        : INT  := 0;
  RAW_MAX        : INT  := 1023;      (* counts at 100 % full scale *)
  N_SAMPLES      : INT  := 4;
  ALARM_PCT      : DINT := 75;        (* high alarm threshold, % of full scale *)
END_VAR
VAR
  buf         : ARRAY[0..3] OF INT;   (* ring buffer of last four samples *)
  idx         : INT  := 0;            (* next write position *)
  initialized : BOOL := FALSE;
  sample      : INT;
  sum_raw     : DINT;
  i           : INT;
  avg_pct     : REAL;                 (* averaged level in %, for diagnostics *)
END_VAR

(* Clamp raw input to valid span *)
sample := level_raw;
IF sample < RAW_MIN THEN
  sample := RAW_MIN;
ELSIF sample > RAW_MAX THEN
  sample := RAW_MAX;
END_IF;

(* On first scan, pre-fill buffer so the average is meaningful immediately *)
IF NOT initialized THEN
  FOR i := 0 TO 3 DO
    buf[i] := sample;
  END_FOR;
  idx := 0;
  initialized := TRUE;
END_IF;

(* Store newest sample in ring buffer *)
buf[idx] := sample;
idx := idx + 1;
IF idx >= N_SAMPLES THEN
  idx := 0;
END_IF;

(* Sum of last four samples *)
sum_raw := 0;
FOR i := 0 TO 3 DO
  sum_raw := sum_raw + INT_TO_DINT(buf[i]);
END_FOR;

(* Averaged level in percent (informational) *)
avg_pct := DINT_TO_REAL(sum_raw) / 4.0 * 100.0 / 1023.0;

(* Exact integer comparison:
   (sum/4)/1023*100 >= 75  <=>  sum*100 >= 75*1023*4 *)
high_alarm := (sum_raw * 100) >= (ALARM_PCT * INT_TO_DINT(RAW_MAX) * INT_TO_DINT(N_SAMPLES));

END_FUNCTION_BLOCK
