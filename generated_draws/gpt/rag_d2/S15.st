FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    samples : ARRAY [0..3] OF INT := [0, 0, 0, 0];
    sample_index : INT := 0;
    sample_count : INT := 0;
    sample_sum : DINT := 0;
    average_raw : REAL := 0.0;
END_VAR

(* Replace the oldest sample on each 100 ms scan. *)
sample_sum := sample_sum - INT_TO_DINT(samples[sample_index])
              + INT_TO_DINT(level_raw);
samples[sample_index] := level_raw;
sample_index := (sample_index + 1) MOD 4;

(* During startup, average only the samples collected so far. *)
IF sample_count < 4 THEN
    sample_count := sample_count + 1;
END_IF;

average_raw := DINT_TO_REAL(sample_sum) / INT_TO_REAL(sample_count);

(* 75% of full scale is 767.25 counts; alarm is not latched. *)
high_alarm := average_raw >= (0.75 * 1023.0);

END_FUNCTION_BLOCK
