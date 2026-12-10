FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR
  samples     : ARRAY[0..3] OF INT;
  sample_idx  : INT := 0;
  first_scan  : BOOL := TRUE;
  sum         : DINT;
  i           : INT;
END_VAR

IF first_scan THEN
    (* Prime the averaging buffer with the first reading *)
    FOR i := 0 TO 3 DO
        samples[i] := level_raw;
    END_FOR;
    sample_idx := 0;
    first_scan := FALSE;
ELSE
    (* Store current sample in circular buffer *)
    samples[sample_idx] := level_raw;
    sample_idx := sample_idx + 1;
    IF sample_idx > 3 THEN
        sample_idx := 0;
    END_IF;
END_IF;

(* Average of last four raw samples equals sum / 4.
   75% of full scale raw count = 0.75 * 1023 = 767.25.
   Multiply by 4 samples: threshold sum = 3069. *)
sum := samples[0] + samples[1] + samples[2] + samples[3];

high_alarm := (sum >= 3069);

END_FUNCTION_BLOCK
