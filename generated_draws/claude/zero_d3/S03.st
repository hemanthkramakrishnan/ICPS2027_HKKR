FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total      : DINT := 0;   (* DINT: 50,000 exceeds INT range of 32,767 *)
  flow_clamp : DINT := 0;   (* sanitized per-scan increment *)
END_VAR
VAR CONSTANT
  BATCH_LIMIT : DINT := 50000;
  FLOW_MIN    : DINT := 0;
  FLOW_MAX    : DINT := 1023;
END_VAR

(* Reset has priority: clear total and output, skip accumulation this scan *)
IF reset THEN
  total := 0;
  batch_done := FALSE;
ELSE
  (* Clamp raw input to valid sensor range to reject bad/negative counts *)
  flow_clamp := INT_TO_DINT(flow_raw);
  IF flow_clamp < FLOW_MIN THEN
    flow_clamp := FLOW_MIN;
  ELSIF flow_clamp > FLOW_MAX THEN
    flow_clamp := FLOW_MAX;
  END_IF;

  (* Accumulate only until the batch limit is reached;
     this bounds the total and prevents any overflow *)
  IF total < BATCH_LIMIT THEN
    total := total + flow_clamp;
  END_IF;

  (* Latch batch_done once the limit is reached; cleared only by reset *)
  IF total >= BATCH_LIMIT THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
