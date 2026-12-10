FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  buf       : ARRAY[0..3] OF INT;  (* ring buffer of last four samples *)
  idx       : INT := 0;            (* next write position *)
  count     : INT := 0;            (* number of valid samples (0..4) *)
  sample    : INT;
  sum       : DINT;
  i         : INT;
  avg_raw   : REAL;
  avg_pct   : REAL;
END_VAR
VAR CONSTANT
  RAW_MAX       : REAL := 1023.0;
  HIGH_PCT      : REAL := 75.0;
END_VAR

  (* Clamp raw input to the valid span *)
  sample := level_raw;
  IF sample < 0 THEN
    sample := 0;
  ELSIF sample > 1023 THEN
    sample := 1023;
  END_IF;

  (* Store sample in ring buffer (one sample per scan) *)
  buf[idx] := sample;
  idx := idx + 1;
  IF idx > 3 THEN
    idx := 0;
  END_IF;
  IF count < 4 THEN
    count := count + 1;
  END_IF;

  (* Average over the valid samples (all four once filled) *)
  sum := 0;
  FOR i := 0 TO count - 1 DO
    sum := sum + INT_TO_DINT(buf[i]);
  END_FOR;
  avg_raw := DINT_TO_REAL(sum) / INT_TO_REAL(count);

  (* Scale to percent of full scale *)
  avg_pct := avg_raw * 100.0 / RAW_MAX;

  (* High alarm at or above 75 % *)
  high_alarm := avg_pct >= HIGH_PCT;

END_FUNCTION_BLOCK
