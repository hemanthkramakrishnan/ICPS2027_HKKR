FUNCTION_BLOCK FlowTotalizer
VAR_INPUT flow_raw : INT; reset : BOOL; END_VAR
VAR_OUTPUT batch_done : BOOL; END_VAR
VAR total : DINT; END_VAR
IF reset THEN total := 0; ELSE total := total + INT_TO_DINT(flow_raw); END_IF;
batch_done := total >= 50000;
END_FUNCTION_BLOCK
