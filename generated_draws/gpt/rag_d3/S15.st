FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    samples : ARRAY[0..3] OF INT := [0, 0, 0, 0];
    index : INT := 0;
    sample_count : INT := 0;
    sample_sum : DINT := 0;
    average_raw : REAL;
END_VAR

(* Replace the oldest sample each scan. *)
sample_sum := sample_sum - INT_TO_DINT(samples[index]);
samples[index] := level_raw;
sample_sum := sample_sum + INT_TO_DINT(level_raw);

index := index + 1;
IF index >= 4 THEN
    index := 0;
END_IF;

(* During startup, average only the samples received so far. *)
IF sample_count < 4 THEN
    sample_count := sample_count + 1;
END_IF;

average_raw := DINT_TO_REAL(sample_sum) / INT_TO_REAL(sample_count);

(* 75% of 1023 counts = 767.25 counts. *)
high_alarm := average_raw >= 767.25;

END_FUNCTION_BLOCK
