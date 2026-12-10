FUNCTION_BLOCK ValveOutput
VAR_INPUT
    demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
    valve_out : INT;
END_VAR
VAR
    clamped_pct : INT;
END_VAR

(* Clamp demand to 0..100 percent. *)
IF demand_pct < 0 THEN
    clamped_pct := 0;
ELSIF demand_pct > 100 THEN
    clamped_pct := 100;
ELSE
    clamped_pct := demand_pct;
END_IF;

(* Scale using DINT arithmetic to avoid intermediate overflow.
   Fractional counts are truncated. *)
valve_out := DINT_TO_INT(
    (INT_TO_DINT(clamped_pct) * DINT#4095) / DINT#100
);

END_FUNCTION_BLOCK
