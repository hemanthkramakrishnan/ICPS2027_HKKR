(* S05 - Pressure deviation alarm
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Header pressure is measured, and its setpoint is entered by the operator, both as raw counts 0
   to 1023 over the same span. Raise the deviation alarm when the measured pressure differs from
   the setpoint by more than 50 counts in either direction.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 3 min
*)
FUNCTION_BLOCK PressureDeviation
VAR_INPUT
  pv_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  sp_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  dev_alarm : BOOL;
END_VAR
VAR CONSTANT
  alarm_limit : INT := 50;
END_VAR
VAR
  dev_val : INT;
END_VAR

dev_val := ABS(pv_raw - sp_raw);
IF dev_val > alarm_limit THEN
  dev_alarm := TRUE;
ELSE
  dev_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
