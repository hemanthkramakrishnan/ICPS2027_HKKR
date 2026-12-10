FUNCTION_BLOCK ValveOutput
VAR_INPUT
    demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
    valve_out : INT;
END_VAR
VAR
    clamped_pct : INT;
    raw_counts : DINT;
END_VAR

IF demand_pct < 0 THEN
    clamped_pct := 0;
ELSIF demand_pct > 100 THEN
    clamped_pct := 100;
ELSE
    clamped_pct := demand_pct;
END_IF;

(* Linear scale: 0% = 0 counts, 100% = 4095 counts, rounded to nearest count *)
raw_counts := (INT_TO_DINT(clamped_pct) * DINT#4095 + DINT#50) / DINT#100;
valve_out := DINT_TO_INT(raw_counts);

END_FUNCTION_BLOCK
