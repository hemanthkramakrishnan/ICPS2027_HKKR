FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total : DINT := 0;   (* accumulated volume; DINT because 50,000 exceeds the INT range *)
  flow  : DINT := 0;   (* validated flow for this scan *)
END_VAR
VAR CONSTANT
  BATCH_LIMIT : DINT := 50000;
  RAW_MAX     : DINT := 1023;
  TOTAL_MAX   : DINT := 2147483647;  (* saturation value to prevent overflow *)
END_VAR

IF reset THEN
  (* Reset has priority: clear the total and the done flag *)
  total      := 0;
  batch_done := FALSE;
ELSE
  (* Validate and clamp the raw flow value to 0..1023 *)
  flow := INT_TO_DINT(flow_raw);
  IF flow < 0 THEN
    flow := 0;
  ELSIF flow > RAW_MAX THEN
    flow := RAW_MAX;
  END_IF;

  (* Accumulate with overflow protection *)
  IF total <= (TOTAL_MAX - flow) THEN
    total := total + flow;
  ELSE
    total := TOTAL_MAX;
  END_IF;

  (* The total only increases until reset, so batch_done stays on once set *)
  IF total >= BATCH_LIMIT THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
