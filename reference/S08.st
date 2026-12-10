(* S08 - Analog output scaling
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Compute the command for control valve CV-108. The demand is an operator-entered percentage.
   Clamp it to 0 to 100 percent, then convert it to the analog output's raw range of 0 to 4095
   counts, linear, so 0% gives 0 counts and 100% gives 4095 counts.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 10 min
*)
FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR CONSTANT
  raw_min : INT := 0;
  raw_max : INT := 4095;
  pct_min : INT := 0;
  pct_max : INT := 100;
END_VAR
VAR
  clamped_pct : INT;
END_VAR

clamped_pct := LIMIT(pct_min, demand_pct, pct_max);

valve_out := REAL_TO_INT((INT_TO_REAL(clamped_pct - pct_min) / INT_TO_REAL(pct_max - pct_min)) * INT_TO_REAL(raw_max - raw_min) + INT_TO_REAL(raw_min));

END_FUNCTION_BLOCK
