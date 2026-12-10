FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
    level_raw : INT; (* raw counts 0-1023 *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    samples : ARRAY[0..3] OF INT;
    sum : DINT;
    avg : REAL;
END_VAR

(* Shift last samples and insert new one *)
samples[3] := samples[2];
samples[2] := samples[1];
samples[1] := samples[0];
samples[0] := level_raw;

(* Average the last four samples *)
sum := INT_TO_DINT(samples[0]) + INT_TO_DINT(samples[1]) + INT_TO_DINT(samples[2]) + INT_TO_DINT(samples[3]);
avg := DINT_TO_REAL(sum) / 4.0;

(* 75% of 1023 counts = 767.25 counts *)
high_alarm := avg >= 767.25;

END_FUNCTION_BLOCK
