FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct_clamped : INT;
  counts      : DINT;
END_VAR
  (* Clamp operator demand to the valid 0..100 % range *)
  IF demand_pct < 0 THEN
    pct_clamped := 0;
  ELSIF demand_pct > 100 THEN
    pct_clamped := 100;
  ELSE
    pct_clamped := demand_pct;
  END_IF;

  (* Linear scaling 0..100 % -> 0..4095 counts.
     Done in DINT so that 100 * 4095 = 409500 cannot overflow INT.
     The +50 term rounds to the nearest count. Because the value is
     never negative, integer division truncation gives correct rounding. *)
  counts := (INT_TO_DINT(pct_clamped) * DINT#4095 + DINT#50) / DINT#100;

  (* Final safety limit on the raw output range *)
  IF counts < DINT#0 THEN
    counts := DINT#0;
  ELSIF counts > DINT#4095 THEN
    counts := DINT#4095;
  END_IF;

  valve_out := DINT_TO_INT(counts);
END_FUNCTION_BLOCK
