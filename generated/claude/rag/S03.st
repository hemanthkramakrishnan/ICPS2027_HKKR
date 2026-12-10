FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total     : DINT := 0;           (* accumulated volume, DINT avoids INT overflow at 32767 *)
  flow_clip : DINT;                (* validated per-scan increment *)
END_VAR
VAR CONSTANT
  BATCH_SIZE : DINT := 50000;      (* batch target in units *)
  FLOW_MAX   : DINT := 1023;       (* max valid raw count per scan *)
  TOTAL_MAX  : DINT := 2000000000; (* saturation limit to prevent DINT overflow *)
END_VAR

(* Reset has priority: clear total and batch flag *)
IF reset THEN
  total := 0;
  batch_done := FALSE;
ELSE
  (* Validate / clamp raw input to the specified range 0..1023 *)
  flow_clip := INT_TO_DINT(flow_raw);
  IF flow_clip < 0 THEN
    flow_clip := 0;
  ELSIF flow_clip > FLOW_MAX THEN
    flow_clip := FLOW_MAX;
  END_IF;

  (* Accumulate with saturation to avoid overflow on long runs *)
  IF total <= TOTAL_MAX - flow_clip THEN
    total := total + flow_clip;
  ELSE
    total := TOTAL_MAX;
  END_IF;

  (* Latch batch_done once the target is reached; cleared only by reset *)
  IF total >= BATCH_SIZE THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
