FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  samples      : ARRAY[0..3] OF INT;
  write_index  : INT := 0;
  sample_count : INT := 0;
  sample_sum   : DINT := 0;
END_VAR

(* During startup, average only the samples collected so far. *)
IF sample_count < 4 THEN
  sample_count := sample_count + 1;
ELSE
  sample_sum := sample_sum - INT_TO_DINT(samples[write_index]);
END_IF;

samples[write_index] := level_raw;
sample_sum := sample_sum + INT_TO_DINT(level_raw);

write_index := write_index + 1;
IF write_index >= 4 THEN
  write_index := 0;
END_IF;

(* Average >= 0.75 * 1023; compare without division or rounding. *)
high_alarm := (sample_sum * DINT#4) >=
              (INT_TO_DINT(sample_count) * DINT#3069);

END_FUNCTION_BLOCK
