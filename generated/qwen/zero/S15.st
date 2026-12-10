FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
    level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    samples : ARRAY[0..3] OF INT;
    index : INT := 0;
    sum : DINT := 0;
    first_scan : BOOL := TRUE;
    i : INT;
END_VAR

IF first_scan THEN
    FOR i := 0 TO 3 DO
        samples[i] := level_raw;
    END_FOR;
    sum := 4 * level_raw;
    first_scan := FALSE;
ELSE
    sum := sum - samples[index] + level_raw;
    samples[index] := level_raw;
    index := (index + 1) MOD 4;
END_IF;

(* 75% of full scale: average >= 767.25 counts, i.e. four-sample sum >= 3069 *)
high_alarm := sum >= 3069;

END_FUNCTION_BLOCK
