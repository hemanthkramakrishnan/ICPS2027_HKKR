FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    samples : ARRAY[0..3] OF INT;
    write_index : INT := 0;
    sample_count : INT := 0;
    total : INT := 0;
    averaged_counts : REAL := 0.0;
    initialized : BOOL := FALSE;
    i : INT := 0;
END_VAR

IF NOT initialized THEN
    FOR i := 0 TO 3 DO
        samples[i] := 0;
    END_FOR;
    write_index := 0;
    sample_count := 0;
    total := 0;
    initialized := TRUE;
END_IF;

total := total - samples[write_index];
samples[write_index] := LIMIT(0, level_raw, 1023);
total := total + samples[write_index];

write_index := (write_index + 1) MOD 4;

IF sample_count < 4 THEN
    sample_count := sample_count + 1;
END_IF;

IF sample_count > 0 THEN
    averaged_counts := INT_TO_REAL(total) / INT_TO_REAL(sample_count);
ELSE
    averaged_counts := 0.0;
END_IF;

high_alarm := averaged_counts >= (0.75 * 1023.0);

END_FUNCTION_BLOCK
