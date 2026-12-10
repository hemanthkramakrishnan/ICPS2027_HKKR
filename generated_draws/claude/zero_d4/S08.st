FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct_clamped : INT;
  raw_calc    : DINT;
END_VAR

(* CV-108 valve command
   1) Clamp operator demand to 0..100 %
   2) Scale linearly to AO raw range 0..4095 counts
   Intermediate math is done in DINT because 100 * 4095 = 409500
   would overflow a 16-bit INT. *)

(* Step 1: clamp demand to 0..100 % *)
IF demand_pct < 0 THEN
  pct_clamped := 0;
ELSIF demand_pct > 100 THEN
  pct_clamped := 100;
ELSE
  pct_clamped := demand_pct;
END_IF;

(* Step 2: linear scaling with rounding to nearest count *)
raw_calc := (INT_TO_DINT(pct_clamped) * DINT#4095 + DINT#50) / DINT#100;

(* Defensive limit on the result before narrowing back to INT *)
IF raw_calc < DINT#0 THEN
  raw_calc := DINT#0;
ELSIF raw_calc > DINT#4095 THEN
  raw_calc := DINT#4095;
END_IF;

valve_out := DINT_TO_INT(raw_calc);

END_FUNCTION_BLOCK
