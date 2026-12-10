FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  samples     : ARRAY[0..3] OF INT;   (* ring buffer of last four samples *)
  idx         : INT := 0;              (* next write position *)
  initialized : BOOL := FALSE;
  sample      : INT;                   (* clamped current sample *)
  sum         : DINT;                  (* sum of the four samples *)
  i           : INT;
END_VAR

  (* Clamp raw input to valid span 0..1023 *)
  sample := level_raw;
  IF sample < 0 THEN
    sample := 0;
  ELSIF sample > 1023 THEN
    sample := 1023;
  END_IF;

  (* On first call, prefill buffer so the average is valid immediately *)
  IF NOT initialized THEN
    FOR i := 0 TO 3 DO
      samples[i] := sample;
    END_FOR;
    idx := 0;
    initialized := TRUE;
  END_IF;

  (* Store newest sample, overwriting the oldest *)
  samples[idx] := sample;
  idx := idx + 1;
  IF idx > 3 THEN
    idx := 0;
  END_IF;

  (* Sum of the last four samples *)
  sum := 0;
  FOR i := 0 TO 3 DO
    sum := sum + INT_TO_DINT(samples[i]);
  END_FOR;

  (* Average% = (sum / 4) / 1023 * 100 >= 75
     <=> sum * 100 >= 75 * 4 * 1023 = 306900  (exact integer comparison) *)
  high_alarm := (sum * 100) >= 306900;

END_FUNCTION_BLOCK
