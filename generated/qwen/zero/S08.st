FUNCTION_BLOCK ValveOutput
VAR_INPUT
    demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
    valve_out : INT;
END_VAR
VAR
    clamped_pct : DINT;
    raw_counts  : DINT;
END_VAR

clamped_pct := INT_TO_DINT(demand_pct);

IF clamped_pct < 0 THEN
    clamped_pct := 0;
ELSIF clamped_pct > 100 THEN
    clamped_pct := 100;
END_IF;

raw_counts := (clamped_pct * 4095) / 100;
valve_out := DINT_TO_INT(raw_counts);

END_FUNCTION_BLOCK
