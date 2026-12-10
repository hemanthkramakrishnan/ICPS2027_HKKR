FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total     : DINT := 0;   (* accumulated volume; DINT because 50,000 exceeds INT range *)
  flow_val  : DINT := 0;   (* sanitized per-scan increment *)
END_VAR
VAR CONSTANT
  BATCH_TARGET : DINT := 50000;  (* batch setpoint in units *)
  FLOW_MAX     : DINT := 1023;   (* maximum valid raw count per scan *)
END_VAR

(*
  FlowTotalizer
  - Called once per scan (100 ms).
  - Adds the per-scan flow count to a running total.
  - batch_done is set when total >= 50,000 units.
  - reset has priority: clears total and batch_done (holding reset keeps total at 0).
  - Raw input is clamped to 0..1023 to reject invalid/negative readings.
  - Total saturates at the target so it can never overflow, no matter how
    long the block runs without a reset.
*)

IF reset THEN
  total := 0;
  batch_done := FALSE;
ELSE
  (* sanitize raw input *)
  flow_val := INT_TO_DINT(flow_raw);
  IF flow_val < 0 THEN
    flow_val := 0;
  ELSIF flow_val > FLOW_MAX THEN
    flow_val := FLOW_MAX;
  END_IF;

  (* accumulate with saturation at target to prevent overflow *)
  IF total < BATCH_TARGET THEN
    total := total + flow_val;
    IF total > BATCH_TARGET THEN
      total := BATCH_TARGET;
    END_IF;
  END_IF;

  (* batch completion flag, remains on until reset *)
  batch_done := total >= BATCH_TARGET;
END_IF;

END_FUNCTION_BLOCK
