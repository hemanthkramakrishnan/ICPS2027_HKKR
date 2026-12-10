FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  samples : ARRAY [0..3] OF INT := [0, 0, 0, 0];
  next_index : INT := 0;
  sample_count : INT := 0;
  sample_sum : INT := 0;
END_VAR

(* Replace the oldest sample once the four-sample buffer is full. *)
sample_sum := sample_sum - samples[next_index] + level_raw;
samples[next_index] := level_raw;

next_index := next_index + 1;
IF next_index >= 4 THEN
  next_index := 0;
END_IF;

(* During startup, average only the samples actually received. *)
IF sample_count < 4 THEN
  sample_count := sample_count + 1;
END_IF;

(* Average >= 0.75 * 1023, without integer-division truncation.
   Both products remain within the INT range for valid inputs. *)
high_alarm := (sample_sum * 4) >= (sample_count * 3069);

END_FUNCTION_BLOCK
