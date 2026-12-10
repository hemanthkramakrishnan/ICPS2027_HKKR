FUNCTION_BLOCK ValveOutput
VAR_INPUT
    demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
    valve_out : INT;
END_VAR

IF demand_pct <= 0 THEN
    valve_out := 0;
ELSIF demand_pct >= 100 THEN
    valve_out := 4095;
ELSE
    valve_out := DINT_TO_INT(INT_TO_DINT(demand_pct) * DINT#4095 / DINT#100);
END_IF;

END_FUNCTION_BLOCK
