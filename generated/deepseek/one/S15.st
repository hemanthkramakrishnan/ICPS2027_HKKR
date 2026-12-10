FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  samples : ARRAY[0..3] OF INT;
  idx : INT := 0;
  sum : DINT := 0;
END_VAR

  (* Update sliding window sum *)
  sum := sum - samples[idx] + level_raw;
  samples[idx] := level_raw;
  idx := (idx + 1) MOD 4;

  (* 75% of full scale: 0.75 * 1023 = 767.25 counts.
     Four-sample sum threshold: 4 * 767.25 = 3069 *)
  high_alarm := sum >= 3069;
END_FUNCTION_BLOCK
