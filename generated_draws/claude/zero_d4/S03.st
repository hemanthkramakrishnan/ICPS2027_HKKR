FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total     : DINT := 0;      (* accumulated volume; DINT because 50,000 exceeds INT range *)
  flow_clip : DINT;           (* validated per-scan increment *)
END_VAR
VAR CONSTANT
  BATCH_LIMIT : DINT := 50000;
  RAW_MIN     : DINT := 0;
  RAW_MAX     : DINT := 1023;
END_VAR

(* Reset has priority: clear total and done flag, ignore flow this scan *)
IF reset THEN
  total := 0;
  batch_done := FALSE;
ELSE
  (* Validate the raw input: clamp to the specified 0..1023 range so that
     a faulty/negative reading cannot decrement or spike the total *)
  flow_clip := INT_TO_DINT(flow_raw);
  IF flow_clip < RAW_MIN THEN
    flow_clip := RAW_MIN;
  ELSIF flow_clip > RAW_MAX THEN
    flow_clip := RAW_MAX;
  END_IF;

  (* Accumulate only until the batch limit is reached; saturate at the limit
     so the accumulator can never overflow while waiting for a reset *)
  IF total < BATCH_LIMIT THEN
    total := total + flow_clip;
    IF total >= BATCH_LIMIT THEN
      total := BATCH_LIMIT;
    END_IF;
  END_IF;

  (* Batch done latches on once the limit is reached; cleared only by reset *)
  IF total >= BATCH_LIMIT THEN
    batch_done := TRUE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
