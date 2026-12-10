FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total      : DINT := 0;        (* accumulated volume, 32-bit to avoid INT overflow *)
  flow_clamp : DINT;             (* validated per-scan increment *)
END_VAR
VAR CONSTANT
  BATCH_LIMIT : DINT := 50000;   (* batch target in units *)
  FLOW_MAX    : DINT := 1023;    (* max valid raw count per scan *)
END_VAR

(* Reset has priority: clear total and batch flag *)
IF reset THEN
  total := 0;
  batch_done := FALSE;
ELSE
  (* Validate / clamp raw input to its specified range 0..1023 *)
  flow_clamp := INT_TO_DINT(flow_raw);
  IF flow_clamp < 0 THEN
    flow_clamp := 0;
  ELSIF flow_clamp > FLOW_MAX THEN
    flow_clamp := FLOW_MAX;
  END_IF;

  (* Accumulate until limit reached; saturate to prevent unbounded growth/overflow *)
  IF total < BATCH_LIMIT THEN
    total := total + flow_clamp;
  END_IF;

  (* Latch batch_done once the total reaches the target *)
  IF total >= BATCH_LIMIT THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
