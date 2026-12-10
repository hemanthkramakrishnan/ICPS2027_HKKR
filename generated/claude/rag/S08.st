FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  clamped_pct : INT;   (* demand limited to 0..100 % *)
  raw_dint    : DINT;  (* intermediate in DINT to avoid INT overflow *)
END_VAR

(* CV-108 command: clamp operator demand to 0..100 %, scale linearly to 0..4095 counts *)

(* 1) Clamp operator entry to valid percentage range *)
IF demand_pct < 0 THEN
  clamped_pct := 0;
ELSIF demand_pct > 100 THEN
  clamped_pct := 100;
ELSE
  clamped_pct := demand_pct;
END_IF;

(* 2) Scale in DINT: 100 * 4095 = 409500 would overflow INT (max 32767).
      Add half the divisor (50) for round-to-nearest instead of truncation.
      0 % -> 0 counts, 100 % -> (409500 + 50) / 100 = 4095 counts. *)
raw_dint := (INT_TO_DINT(clamped_pct) * 4095 + 50) / 100;

(* 3) Defensive limit of the raw value to the AO range before conversion *)
IF raw_dint < 0 THEN
  raw_dint := 0;
ELSIF raw_dint > 4095 THEN
  raw_dint := 4095;
END_IF;

valve_out := DINT_TO_INT(raw_dint);

END_FUNCTION_BLOCK
