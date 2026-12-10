FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  buf         : ARRAY[0..3] OF INT;   (* ring buffer of last four samples *)
  idx         : INT := 0;             (* next write position *)
  initialized : BOOL := FALSE;        (* buffer pre-filled on first scan *)
  sample      : INT;                  (* clamped current sample *)
  sum         : DINT;
  avg_raw     : REAL;
  avg_pct     : REAL;
  i           : INT;
END_VAR
VAR CONSTANT
  RAW_MIN     : INT  := 0;
  RAW_MAX     : INT  := 1023;
  ALARM_PCT   : REAL := 75.0;
END_VAR

(* Clamp raw input to the valid span *)
sample := level_raw;
IF sample < RAW_MIN THEN
  sample := RAW_MIN;
ELSIF sample > RAW_MAX THEN
  sample := RAW_MAX;
END_IF;

(* On first scan, pre-fill the buffer so the average is valid immediately *)
IF NOT initialized THEN
  FOR i := 0 TO 3 DO
    buf[i] := sample;
  END_FOR;
  idx := 0;
  initialized := TRUE;
END_IF;

(* Store newest sample, overwriting the oldest *)
buf[idx] := sample;
idx := idx + 1;
IF idx > 3 THEN
  idx := 0;
END_IF;

(* Average of last four samples *)
sum := 0;
FOR i := 0 TO 3 DO
  sum := sum + INT_TO_DINT(buf[i]);
END_FOR;
avg_raw := DINT_TO_REAL(sum) / 4.0;

(* Convert to percent of full scale *)
avg_pct := (avg_raw - INT_TO_REAL(RAW_MIN)) * 100.0
           / (INT_TO_REAL(RAW_MAX) - INT_TO_REAL(RAW_MIN));

(* High alarm at or above 75 % of full scale *)
high_alarm := avg_pct >= ALARM_PCT;

END_FUNCTION_BLOCK
