FUNCTION_BLOCK ValveOutput
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  clamped_pct : INT;   (* demand limited to 0..100 % *)
  raw_dint    : DINT;  (* intermediate in 32-bit to avoid INT overflow *)
END_VAR
VAR CONSTANT
  PCT_MIN   : INT  := 0;
  PCT_MAX   : INT  := 100;
  RAW_MIN   : DINT := 0;
  RAW_MAX   : DINT := 4095;
END_VAR

(* CV-108 valve command scaling                                   *)
(* 1. Clamp operator demand to 0..100 %                           *)
(* 2. Scale linearly to 0..4095 counts                            *)
(*    Arithmetic done in DINT: 100 * 4095 = 409500 exceeds INT    *)
(*    range (32767), so INT math would overflow.                  *)

(* Step 1: clamp *)
IF demand_pct < PCT_MIN THEN
  clamped_pct := PCT_MIN;
ELSIF demand_pct > PCT_MAX THEN
  clamped_pct := PCT_MAX;
ELSE
  clamped_pct := demand_pct;
END_IF;

(* Step 2: linear scaling with rounding to nearest count          *)
(* raw = pct * 4095 / 100, +50 for round-half-up (pct >= 0 here)  *)
raw_dint := (INT_TO_DINT(clamped_pct) * (RAW_MAX - RAW_MIN)
             + DINT#50) / DINT#100 + RAW_MIN;

(* Defensive limit on the raw value before narrowing to INT *)
IF raw_dint < RAW_MIN THEN
  raw_dint := RAW_MIN;
ELSIF raw_dint > RAW_MAX THEN
  raw_dint := RAW_MAX;
END_IF;

valve_out := DINT_TO_INT(raw_dint);

END_FUNCTION_BLOCK
