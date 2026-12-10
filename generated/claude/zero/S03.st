FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total      : DINT := 0;   (* accumulated volume; DINT because 50,000 exceeds INT range *)
  flow_clamp : DINT := 0;   (* validated per-scan increment *)
END_VAR
VAR CONSTANT
  BATCH_LIMIT : DINT := 50000;
  FLOW_MIN    : DINT := 0;
  FLOW_MAX    : DINT := 1023;
END_VAR

(* Reset has priority: clear total and output, no accumulation this scan *)
IF reset THEN
  total      := 0;
  batch_done := FALSE;
ELSE
  (* Validate raw input: reject negative or out-of-range counts *)
  flow_clamp := INT_TO_DINT(flow_raw);
  IF flow_clamp < FLOW_MIN THEN
    flow_clamp := FLOW_MIN;
  ELSIF flow_clamp > FLOW_MAX THEN
    flow_clamp := FLOW_MAX;
  END_IF;

  (* Accumulate only until the batch limit is reached; saturate to prevent overflow *)
  IF total < BATCH_LIMIT THEN
    total := total + flow_clamp;
    IF total > BATCH_LIMIT THEN
      total := BATCH_LIMIT;
    END_IF;
  END_IF;

  (* Batch complete once total reaches limit; stays latched until reset *)
  IF total >= BATCH_LIMIT THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
