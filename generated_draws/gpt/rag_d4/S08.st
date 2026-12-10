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

clamped_pct := INT_TO_DINT(demand_pct);
IF clamped_pct < DINT#0 THEN
    clamped_pct := DINT#0;
ELSIF clamped_pct > DINT#100 THEN
    clamped_pct := DINT#100;
END_IF;

(* Scale using 32-bit arithmetic; fractional counts are truncated. *)
valve_out := DINT_TO_INT((clamped_pct * DINT#4095) / DINT#100);

END_FUNCTION_BLOCK
