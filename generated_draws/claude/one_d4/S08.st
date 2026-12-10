FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct_clamped : INT;
  raw_dint    : DINT;
END_VAR
  (* Clamp operator demand to 0..100 % *)
  pct_clamped := LIMIT(0, demand_pct, 100);

  (* Scale to 0..4095 counts. Use DINT arithmetic because
     100 * 4095 = 409500 would overflow INT (max 32767).
     Add half the divisor so the result rounds to the nearest count. *)
  raw_dint := (INT_TO_DINT(pct_clamped) * DINT#4095 + DINT#50) / DINT#100;

  (* Defensive clamp to the AO raw range before narrowing to INT *)
  raw_dint := LIMIT(DINT#0, raw_dint, DINT#4095);

  valve_out := DINT_TO_INT(raw_dint);
END_FUNCTION_BLOCK
