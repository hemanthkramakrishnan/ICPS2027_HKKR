FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct_clamped : INT;   (* demand limited to 0..100 % *)
  raw_dint    : DINT;  (* intermediate in DINT: 100 * 4095 = 409500 overflows INT *)
END_VAR

  (* 1) Clamp operator entry to the valid 0..100 % range *)
  pct_clamped := LIMIT(0, demand_pct, 100);

  (* 2) Linear scaling 0..100 % -> 0..4095 counts, with rounding to nearest count.
        Done in DINT to avoid 16-bit overflow of the product. *)
  raw_dint := (INT_TO_DINT(pct_clamped) * 4095 + 50) / 100;

  (* 3) Safety clamp of the raw value to the AO range before conversion *)
  raw_dint := LIMIT(0, raw_dint, 4095);

  valve_out := DINT_TO_INT(raw_dint);

END_FUNCTION_BLOCK
