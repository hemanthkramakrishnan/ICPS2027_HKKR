FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct_clamped : INT;   (* demand limited to 0..100 % *)
  raw_dint    : DINT;  (* intermediate in DINT to avoid INT overflow (100*4095 = 409500) *)
END_VAR

(*
  CV-108 valve command
  - Clamp operator demand to 0..100 %
  - Scale linearly to 0..4095 counts (0 % -> 0, 100 % -> 4095)
  - Integer math done in DINT with round-half-up
*)

(* 1. Clamp demand to 0..100 % *)
IF demand_pct < 0 THEN
  pct_clamped := 0;
ELSIF demand_pct > 100 THEN
  pct_clamped := 100;
ELSE
  pct_clamped := demand_pct;
END_IF;

(* 2. Scale to raw counts in DINT, rounded to nearest count *)
raw_dint := (INT_TO_DINT(pct_clamped) * DINT#4095 + DINT#50) / DINT#100;

(* 3. Safety limit on the raw range before converting back to INT *)
IF raw_dint < DINT#0 THEN
  raw_dint := DINT#0;
ELSIF raw_dint > DINT#4095 THEN
  raw_dint := DINT#4095;
END_IF;

valve_out := DINT_TO_INT(raw_dint);

END_FUNCTION_BLOCK
