FUNCTION_BLOCK PumpDryRun
(* Pump P-102 dry-run protection for tank T-102.
   The block is called once per scan (100 ms).
   level_raw spans 0..1023 counts, which maps linearly to 0..100 % level.
   The pump may run only when run_cmd is TRUE and the level is strictly above 10 %.
   At a level of 10 % or below the pump stops.
   A raw value outside 0..1023 is treated as a transmitter fault.
   On a fault the pump stops (fail-safe). *)
VAR_INPUT
  run_cmd   : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  raw_min      : INT := 0;       (* raw count at 0 % level *)
  raw_max      : INT := 1023;    (* raw count at 100 % level *)
  low_limit_pct: DINT := 10;     (* dry-run trip limit in % *)
  level_ok     : BOOL;           (* level strictly above the limit *)
  sensor_fault : BOOL;           (* raw value out of range *)
  level_pct_x  : DINT;           (* level in % times the span, kept as an integer for an exact compare *)
END_VAR

(* Validate the transmitter signal *)
sensor_fault := (level_raw < raw_min) OR (level_raw > raw_max);

IF sensor_fault THEN
  level_ok := FALSE;
ELSE
  (* Required condition: level % = (raw - min) * 100 / (max - min) > 10.
     Multiply both sides by the span so the compare uses integers only.
     This avoids REAL rounding right at the 10 % boundary. *)
  level_pct_x := INT_TO_DINT(level_raw - raw_min) * 100;
  level_ok := level_pct_x > (low_limit_pct * INT_TO_DINT(raw_max - raw_min));
END_IF;

(* Run permissive: operator command AND level above 10 % AND a healthy sensor *)
pump_run := run_cmd AND level_ok AND NOT sensor_fault;

END_FUNCTION_BLOCK
