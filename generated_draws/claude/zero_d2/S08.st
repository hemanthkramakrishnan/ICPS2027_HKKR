FUNCTION_BLOCK ValveOutput
(* CV-108 command: clamp operator demand to 0..100 %, then scale
   linearly to analog output raw range 0..4095 counts.
   0 % -> 0 counts, 100 % -> 4095 counts.
   Called once per scan (100 ms). *)
VAR_INPUT
  demand_pct : INT;  (* operator entry, any value *)
END_VAR
VAR_OUTPUT
  valve_out : INT;
END_VAR
VAR
  pct_clamped : INT;   (* demand limited to 0..100 *)
  raw_calc    : DINT;  (* wide intermediate: 100 * 4095 = 409500 overflows INT *)
END_VAR
VAR CONSTANT
  PCT_MIN   : INT  := 0;
  PCT_MAX   : INT  := 100;
  RAW_MIN   : DINT := 0;
  RAW_MAX   : DINT := 4095;
END_VAR

(* 1. Clamp operator entry to valid percentage range *)
IF demand_pct < PCT_MIN THEN
  pct_clamped := PCT_MIN;
ELSIF demand_pct > PCT_MAX THEN
  pct_clamped := PCT_MAX;
ELSE
  pct_clamped := demand_pct;
END_IF;

(* 2. Linear scale to raw counts using DINT to avoid INT overflow.
      +50 gives round-to-nearest on the integer division by 100
      (operands are non-negative after clamping). *)
raw_calc := (INT_TO_DINT(pct_clamped) * (RAW_MAX - RAW_MIN) + 50) / 100 + RAW_MIN;

(* 3. Defensive limit on the raw value before narrowing to INT *)
IF raw_calc < RAW_MIN THEN
  raw_calc := RAW_MIN;
ELSIF raw_calc > RAW_MAX THEN
  raw_calc := RAW_MAX;
END_IF;

valve_out := DINT_TO_INT(raw_calc);

END_FUNCTION_BLOCK
