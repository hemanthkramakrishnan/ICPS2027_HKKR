FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct : INT;
  raw_counts : DINT;
END_VAR

IF demand_pct < 0 THEN
    pct := 0;
ELSIF demand_pct > 100 THEN
    pct := 100;
ELSE
    pct := demand_pct;
END_IF;

raw_counts := INT_TO_DINT(pct) * 4095 / 100;
valve_out := DINT_TO_INT(raw_counts);

END_FUNCTION_BLOCK
