FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN       : INT  := 0;
  RAW_MAX       : INT  := 1023;
  LEVEL_MIN_PCT : REAL := 10.0;   (* dry-run protection limit, % *)
END_VAR
VAR
  level_pct    : REAL;            (* scaled tank level 0..100 % *)
  sensor_ok    : BOOL;            (* raw value within valid span *)
  level_ok     : BOOL;            (* level strictly above 10 % *)
END_VAR

(* Validate transmitter signal: out-of-span counts are treated as a fault
   and the pump is stopped (fail-safe). *)
sensor_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

(* Linear scaling: 0..1023 counts -> 0..100 % *)
IF sensor_ok THEN
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);
ELSE
  level_pct := 0.0;
END_IF;

(* Permissive: level must be strictly above 10 %.
   At 10 % or below the pump must stop. *)
level_ok := sensor_ok AND (level_pct > LEVEL_MIN_PCT);

(* Pump runs only while operator command is on and level permissive is met *)
pump_run := run_cmd AND level_ok;

END_FUNCTION_BLOCK
