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
  initialized : BOOL := FALSE;
  sample      : INT;
  sum         : DINT;
  i           : INT;
END_VAR
VAR CONSTANT
  RAW_MIN : INT := 0;
  RAW_MAX : INT := 1023;
  (* Alarm when avg/1023*100 >= 75  <=>  sum/4*100 >= 75*1023
     <=>  sum*100 >= 75*4*1023 = 306900 (exact integer comparison) *)
  ALARM_LIMIT_SCALED : DINT := 306900;
END_VAR

(* Clamp the raw reading to the valid span *)
sample := level_raw;
IF sample < RAW_MIN THEN
  sample := RAW_MIN;
ELSIF sample > RAW_MAX THEN
  sample := RAW_MAX;
END_IF;

(* On the first scan, pre-fill the buffer so the average is valid immediately *)
IF NOT initialized THEN
  FOR i := 0 TO 3 DO
    buf[i] := sample;
  END_FOR;
  idx := 0;
  initialized := TRUE;
END_IF;

(* Store the newest sample in the ring buffer *)
buf[idx] := sample;
idx := idx + 1;
IF idx > 3 THEN
  idx := 0;
END_IF;

(* Sum the last four samples *)
sum := 0;
FOR i := 0 TO 3 DO
  sum := sum + INT_TO_DINT(buf[i]);
END_FOR;

(* High alarm when averaged level >= 75 % of full scale *)
high_alarm := (sum * 100) >= ALARM_LIMIT_SCALED;

END_FUNCTION_BLOCK
