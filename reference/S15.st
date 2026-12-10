(* S15 - Four-sample average alarm
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Smooth the tank level reading by averaging the last four raw samples, each 0 to 1023 for 0 to
   100%. Raise the high alarm when the averaged level is at or above 75% of full scale.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-03   Time taken: 10 min
*)
FUNCTION_BLOCK AveragedAlarm
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  high_alarm : BOOL;
END_VAR
VAR CONSTANT
  raw_min      : INT  := 0;
  raw_max      : INT  := 1023;
  high_alm_pct : REAL := 75.0;
END_VAR
VAR
  buf          : ARRAY[0..3] OF INT;
  buf_init     : BOOL := FALSE;
  sum_raw      : DINT;
  avg_raw      : REAL;
  level_avg_pct: REAL;
END_VAR

(* Cold-start initialization *)
IF NOT buf_init THEN
  buf[0]   := level_raw;
  buf[1]   := level_raw;
  buf[2]   := level_raw;
  buf[3]   := level_raw;
  buf_init := TRUE;
ELSE
  buf[3] := buf[2];
  buf[2] := buf[1];
  buf[1] := buf[0];
  buf[0] := level_raw;
END_IF;

sum_raw := INT_TO_DINT(buf[0]) + INT_TO_DINT(buf[1]) + INT_TO_DINT(buf[2]) + INT_TO_DINT(buf[3]);
avg_raw := DINT_TO_REAL(sum_raw) / 4.0;

level_avg_pct := ((avg_raw - INT_TO_REAL(raw_min)) / INT_TO_REAL(raw_max - raw_min)) * 100.0;

high_alarm := (level_avg_pct >= high_alm_pct);

END_FUNCTION_BLOCK