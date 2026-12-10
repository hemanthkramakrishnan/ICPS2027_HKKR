FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR CONSTANT
  BATCH_TARGET : DINT := 50000;
  RAW_MIN      : INT  := 0;
  RAW_MAX      : INT  := 1023;
END_VAR
VAR
  total     : DINT := 0;   (* DINT: 50,000 exceeds INT range *)
  flow_inc  : DINT;        (* validated per-scan increment *)
END_VAR

  IF reset THEN
    (* Reset has priority: clear the total and the done flag *)
    total      := 0;
    batch_done := FALSE;
  ELSE
    (* Clamp the raw value to the valid sensor range so that noise
       or a faulty value cannot corrupt the total *)
    IF flow_raw < RAW_MIN THEN
      flow_inc := INT_TO_DINT(RAW_MIN);
    ELSIF flow_raw > RAW_MAX THEN
      flow_inc := INT_TO_DINT(RAW_MAX);
    ELSE
      flow_inc := INT_TO_DINT(flow_raw);
    END_IF;

    (* Accumulate only while the batch is not yet complete.
       This also prevents the total from growing without bound
       (and eventually overflowing) if reset is never applied *)
    IF NOT batch_done THEN
      total := total + flow_inc;
      IF total >= BATCH_TARGET THEN
        batch_done := TRUE;   (* latched until reset *)
      END_IF;
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
