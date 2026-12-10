(* S02 - Pump dry-run protection
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Pump P-102 draws from tank T-102. The level transmitter reports raw counts 0 to 1023 for 0 to
   100% level. The pump may run only while the operator run command is on and the tank level is
   above 10%. If the level falls to 10% or below, the pump must stop.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 7 min
*)
FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  level_pct : REAL;
  sensor_ok : BOOL;
END_VAR
VAR CONSTANT
  raw_min : INT := 0;
  raw_max : INT := 1023;
  low_lmt_pct : REAL := 10.0;
END_VAR

sensor_ok := raw_min < level_raw AND level_raw < raw_max;

IF sensor_ok THEN
  level_pct := INT_TO_REAL(level_raw - raw_min) / INT_TO_REAL(raw_max - raw_min) * 100.0;
ELSE
  level_pct := 0.0;
END_IF;

pump_run := run_cmd AND sensor_ok AND (level_pct > low_lmt_pct);

END_FUNCTION_BLOCK
