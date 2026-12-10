FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
    flow_raw : INT;  (* raw counts 0-1023 units per scan *)
    reset : BOOL;
END_VAR
VAR_OUTPUT
    batch_done : BOOL := FALSE;
END_VAR
VAR
    total_volume : LINT := LINT#0;
END_VAR

IF reset THEN
    total_volume := LINT#0;
    batch_done := FALSE;
ELSE
    total_volume := total_volume + INT_TO_LINT(flow_raw);
    batch_done := total_volume >= LINT#50000;
END_IF;

END_FUNCTION_BLOCK
