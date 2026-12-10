FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total     : DINT := 0;      (* DINT: 50,000 exceeds the INT range *)
  increment : DINT;
END_VAR
VAR CONSTANT
  BATCH_LIMIT : DINT := 50000;
  RAW_MAX     : DINT := 1023;
END_VAR

  IF reset THEN
    (* Reset has priority: clear the total and the batch flag *)
    total := 0;
    batch_done := FALSE;
  ELSE
    (* Clamp the raw input to the valid range 0..1023 *)
    increment := INT_TO_DINT(flow_raw);
    IF increment < 0 THEN
      increment := 0;
    ELSIF increment > RAW_MAX THEN
      increment := RAW_MAX;
    END_IF;

    (* Accumulate, saturating well below DINT overflow *)
    IF total <= (DINT#2000000000 - increment) THEN
      total := total + increment;
    END_IF;

    (* Latch batch_done once the target is reached *)
    IF total >= BATCH_LIMIT THEN
      batch_done := TRUE;
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
