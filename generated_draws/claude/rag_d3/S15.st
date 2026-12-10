FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
    level_raw : INT;   (* raw counts 0-1023, linear over 0..100 % *)
END_VAR
VAR_OUTPUT
    high_alarm : BOOL;
END_VAR
VAR
    buf       : ARRAY[0..3] OF INT;  (* ring buffer of last four samples *)
    idx       : INT := 0;            (* next write position *)
    count     : INT := 0;            (* number of valid samples (max 4) *)
    i         : INT;
    sum       : DINT;
    sample    : INT;
    avg_raw   : REAL;
    avg_pct   : REAL;                (* averaged level in percent *)
END_VAR
VAR CONSTANT
    RAW_MIN       : INT  := 0;
    RAW_MAX       : INT  := 1023;
    ALARM_PCT     : REAL := 75.0;
END_VAR

(* clamp the raw input to its valid span *)
sample := LIMIT(RAW_MIN, level_raw, RAW_MAX);

(* store sample into ring buffer *)
buf[idx] := sample;
idx := idx + 1;
IF idx > 3 THEN
    idx := 0;
END_IF;
IF count < 4 THEN
    count := count + 1;
END_IF;

(* average over the valid samples (last four once buffer is full) *)
sum := 0;
FOR i := 0 TO count - 1 DO
    sum := sum + INT_TO_DINT(buf[i]);
END_FOR;
avg_raw := DINT_TO_REAL(sum) / INT_TO_REAL(count);

(* scale to percent of full scale *)
avg_pct := (avg_raw - INT_TO_REAL(RAW_MIN)) * 100.0
           / (INT_TO_REAL(RAW_MAX) - INT_TO_REAL(RAW_MIN));

(* high alarm at or above 75 % *)
high_alarm := avg_pct >= ALARM_PCT;

END_FUNCTION_BLOCK
