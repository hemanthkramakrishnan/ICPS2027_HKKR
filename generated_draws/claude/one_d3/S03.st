FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
  flow_raw : INT;  (* raw counts 0-1023 units per scan *)
  reset : BOOL;
END_VAR
VAR_OUTPUT
  batch_done : BOOL;
END_VAR
VAR
  total      : DINT := 0;          (* accumulated volume; DINT because INT would overflow at 32767 *)
  flow_valid : DINT;               (* range-checked flow increment for this scan *)
END_VAR
VAR CONSTANT
  BATCH_SETPOINT : DINT := 50000;  (* batch complete threshold in units *)
  TOTAL_LIMIT    : DINT := 2000000000; (* saturation limit to prevent DINT overflow *)
  FLOW_MAX       : INT  := 1023;   (* maximum valid raw count per scan *)
END_VAR

  IF reset THEN
    (* Reset is dominant: clear total and batch flag, ignore this scan's flow *)
    total := 0;
    batch_done := FALSE;
  ELSE
    (* Clamp raw input to its valid range to reject noise/faulty values *)
    IF flow_raw < 0 THEN
      flow_valid := 0;
    ELSIF flow_raw > FLOW_MAX THEN
      flow_valid := INT_TO_DINT(FLOW_MAX);
    ELSE
      flow_valid := INT_TO_DINT(flow_raw);
    END_IF;

    (* Accumulate with saturation so the total can never wrap around *)
    IF total <= TOTAL_LIMIT - flow_valid THEN
      total := total + flow_valid;
    ELSE
      total := TOTAL_LIMIT;
    END_IF;

    (* Latch batch_done once the setpoint is reached; held until reset *)
    IF total >= BATCH_SETPOINT THEN
      batch_done := TRUE;
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
