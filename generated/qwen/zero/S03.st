FUNCTION_BLOCK FlowTotalizer
VAR_INPUT
    flow_raw : INT;  (* raw counts 0-1023 units per scan *)
    reset    : BOOL;
END_VAR
VAR_OUTPUT
    batch_done : BOOL;
END_VAR
VAR
    total : DINT := 0;
END_VAR

IF reset THEN
    total := 0;
    batch_done := FALSE;
ELSE
    IF flow_raw > 0 THEN
        total := total + INT_TO_DINT(flow_raw);
    END_IF;

    batch_done := (total >= 50000);
END_IF;

END_FUNCTION_BLOCK
