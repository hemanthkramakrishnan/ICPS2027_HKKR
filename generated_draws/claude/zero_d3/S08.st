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

(* CV-108 command: clamp operator demand to 0..100 %, then scale
   linearly to analog output raw range 0..4095 counts.
   Called once per scan (100 ms). *)

(* 1. Clamp demand to 0..100 % *)
IF demand_pct < 0 THEN
  clamped_pct := 0;
ELSIF demand_pct > 100 THEN
  clamped_pct := 100;
ELSE
  clamped_pct := demand_pct;
END_IF;

(* 2. Scale to 0..4095 counts.
   100 * 4095 = 409500 exceeds INT range (32767), so the
   multiplication is done in DINT. +50 gives round-to-nearest
   (operands are non-negative after clamping). *)
raw_dint := (INT_TO_DINT(clamped_pct) * DINT#4095 + DINT#50) / DINT#100;

(* 3. Defensive limit on the raw output range *)
IF raw_dint < DINT#0 THEN
  raw_dint := DINT#0;
ELSIF raw_dint > DINT#4095 THEN
  raw_dint := DINT#4095;
END_IF;

valve_out := DINT_TO_INT(raw_dint);

END_FUNCTION_BLOCK
