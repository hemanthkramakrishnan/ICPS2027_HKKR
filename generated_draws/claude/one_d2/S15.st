FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  buf       : ARRAY[0..3] OF INT;   (* last four raw samples *)
  idx       : INT := 0;             (* next write position *)
  primed    : BOOL := FALSE;        (* buffer has been initialised *)
  sample    : INT;
  sum       : DINT;
  i         : INT;
END_VAR
VAR CONSTANT
  RAW_MAX     : INT  := 1023;
  N_SAMPLES   : DINT := 4;
  ALARM_PCT   : DINT := 75;
END_VAR

  (* Clamp the raw reading to the valid span *)
  sample := level_raw;
  IF sample < 0 THEN
    sample := 0;
  ELSIF sample > RAW_MAX THEN
    sample := RAW_MAX;
  END_IF;

  (* On the first call, fill the whole buffer with the first sample
     so the average is not dragged down by zero-initialised entries *)
  IF NOT primed THEN
    FOR i := 0 TO 3 DO
      buf[i] := sample;
    END_FOR;
    idx := 0;
    primed := TRUE;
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

  (* Average >= 75 % of full scale:
     (sum / 4) / 1023 * 100 >= 75   <=>   sum * 100 >= 75 * 4 * 1023
     Evaluated in integer arithmetic to avoid rounding issues *)
  high_alarm := (sum * 100) >= (ALARM_PCT * N_SAMPLES * INT_TO_DINT(RAW_MAX));

END_FUNCTION_BLOCK
