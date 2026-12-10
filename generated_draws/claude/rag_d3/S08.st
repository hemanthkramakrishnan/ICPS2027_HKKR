FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct_clamped : INT;   (* demand limited to 0..100 % *)
  raw_dint    : DINT;  (* wide intermediate to avoid INT overflow *)
END_VAR

(* CV-108 valve command
   1. Clamp operator demand to 0..100 %
   2. Scale linearly to AO raw range 0..4095 counts
      (0 % -> 0 counts, 100 % -> 4095 counts)
   Intermediate math is done in DINT because 100 * 4095 = 409500
   would overflow a 16-bit INT. *)

(* Step 1: clamp *)
IF demand_pct < 0 THEN
  pct_clamped := 0;
ELSIF demand_pct > 100 THEN
  pct_clamped := 100;
ELSE
  pct_clamped := demand_pct;
END_IF;

(* Step 2: scale with rounding to nearest count, in DINT *)
raw_dint := (INT_TO_DINT(pct_clamped) * DINT#4095 + DINT#50) / DINT#100;

(* Defensive limit on the raw range before narrowing to INT *)
IF raw_dint < DINT#0 THEN
  raw_dint := DINT#0;
ELSIF raw_dint > DINT#4095 THEN
  raw_dint := DINT#4095;
END_IF;

valve_out := DINT_TO_INT(raw_dint);

END_FUNCTION_BLOCK
