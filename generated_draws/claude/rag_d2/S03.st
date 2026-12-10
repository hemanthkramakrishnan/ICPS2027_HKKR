FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total     : DINT := 0;        (* accumulated volume; DINT because 50,000 exceeds INT range *)
  flow_clip : DINT;             (* validated per-scan increment *)
END_VAR
VAR CONSTANT
  BATCH_SETPOINT : DINT := 50000;
  FLOW_MAX       : DINT := 1023;
END_VAR

(* Reset has priority: clear total and done flag, ignore this scan's flow *)
IF reset THEN
  total := 0;
  batch_done := FALSE;
ELSE
  (* Validate raw input: clamp to the specified 0..1023 range *)
  flow_clip := INT_TO_DINT(flow_raw);
  IF flow_clip < 0 THEN
    flow_clip := 0;
  ELSIF flow_clip > FLOW_MAX THEN
    flow_clip := FLOW_MAX;
  END_IF;

  (* Accumulate, saturating at the setpoint to prevent any overflow *)
  IF total < BATCH_SETPOINT THEN
    total := total + flow_clip;
    IF total > BATCH_SETPOINT THEN
      total := BATCH_SETPOINT;
    END_IF;
  END_IF;

  (* Latch batch complete until reset *)
  IF total >= BATCH_SETPOINT THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
