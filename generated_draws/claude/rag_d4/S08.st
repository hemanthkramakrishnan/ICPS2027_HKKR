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

(* CV-108 command: clamp operator demand to 0..100 %,
   then scale linearly to AO raw range 0..4095 counts.
   Called once per scan (100 ms). *)

(* Clamp operator entry to valid percentage range *)
IF demand_pct < 0 THEN
  pct_clamped := 0;
ELSIF demand_pct > 100 THEN
  pct_clamped := 100;
ELSE
  pct_clamped := demand_pct;
END_IF;

(* Scale in DINT to avoid INT overflow (100 * 4095 = 409500 > 32767).
   Add half the divisor for round-to-nearest. *)
raw_dint := (INT_TO_DINT(pct_clamped) * 4095 + 50) / 100;

(* Defensive limit to AO raw range *)
IF raw_dint < 0 THEN
  raw_dint := 0;
ELSIF raw_dint > 4095 THEN
  raw_dint := 4095;
END_IF;

valve_out := DINT_TO_INT(raw_dint);

END_FUNCTION_BLOCK
