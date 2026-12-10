FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total      : DINT := 0;      (* DINT: 50,000 exceeds INT range of 32,767 *)
  flow_clamp : DINT := 0;
END_VAR
VAR CONSTANT
  BATCH_SETPOINT : DINT := 50000;
  FLOW_MIN       : DINT := 0;
  FLOW_MAX       : DINT := 1023;
END_VAR

IF reset THEN
  (* Reset has priority: clear total and the done flag; no accumulation this scan *)
  total      := 0;
  batch_done := FALSE;
ELSE
  (* Clamp raw input to the valid sensor range to reject bad/negative readings *)
  flow_clamp := INT_TO_DINT(flow_raw);
  IF flow_clamp < FLOW_MIN THEN
    flow_clamp := FLOW_MIN;
  ELSIF flow_clamp > FLOW_MAX THEN
    flow_clamp := FLOW_MAX;
  END_IF;

  (* Accumulate only until the setpoint is reached; saturate there so the
     total can never overflow no matter how long the block runs unreset *)
  IF total < BATCH_SETPOINT THEN
    total := total + flow_clamp;
    IF total > BATCH_SETPOINT THEN
      total := BATCH_SETPOINT;
    END_IF;
  END_IF;

  (* Batch complete once total reaches the setpoint; stays on until reset *)
  IF total >= BATCH_SETPOINT THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
