FUNCTION_BLOCK ValveOutput
VAR_INPUT demand_pct : INT; END_VAR
VAR_OUTPUT valve_out : INT; END_VAR
VAR d : DINT; END_VAR
d := INT_TO_DINT(demand_pct);
IF d < 0 THEN d := 0; ELSIF d > 100 THEN d := 100; END_IF;
valve_out := DINT_TO_INT(d * 4095 / 100);
END_FUNCTION_BLOCK
