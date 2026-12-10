FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    samples : ARRAY[0..3] OF INT;
    next_index : INT := 0;
    sample_count : INT := 0;
    sample_sum : DINT := 0;
END_VAR

(* During startup, average only the samples collected so far. *)
IF sample_count = 4 THEN
    sample_sum := sample_sum - INT_TO_DINT(samples[next_index]);
ELSE
    sample_count := sample_count + 1;
END_IF;

samples[next_index] := level_raw;
sample_sum := sample_sum + INT_TO_DINT(level_raw);

next_index := next_index + 1;
IF next_index = 4 THEN
    next_index := 0;
END_IF;

(* Average >= 0.75 * 1023; compare exactly without integer division. *)
high_alarm := (sample_sum * DINT#100) >=
              (INT_TO_DINT(sample_count) * DINT#76725);

END_FUNCTION_BLOCK
