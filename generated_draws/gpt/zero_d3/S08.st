FUNCTION_BLOCK ValveOutput
VAR_INPUT
    demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
    valve_out : INT;
END_VAR
VAR
    clamped_pct : DINT;
END_VAR

IF demand_pct < 0 THEN
    clamped_pct := DINT#0;
ELSIF demand_pct > 100 THEN
    clamped_pct := DINT#100;
ELSE
    clamped_pct := INT_TO_DINT(demand_pct);
END_IF;

(* Scale using DINT arithmetic to avoid overflow; truncate fractional counts. *)
valve_out := DINT_TO_INT((clamped_pct * DINT#4095) / DINT#100);

END_FUNCTION_BLOCK
