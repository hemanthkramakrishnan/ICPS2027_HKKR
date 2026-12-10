FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  level_pct   : REAL;   (* scaled tank level 0..100 % *)
  sensor_ok   : BOOL;   (* raw value within valid span *)
END_VAR
VAR CONSTANT
  RAW_MIN     : INT  := 0;
  RAW_MAX     : INT  := 1023;
  LOW_LIMIT   : REAL := 10.0;  (* % - pump allowed only strictly above this *)
END_VAR

(* Validate raw signal: out-of-span counts are treated as a transmitter
   fault and handled fail-safe (pump stopped). *)
sensor_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

(* Linear scaling 0..1023 counts -> 0..100 % *)
IF sensor_ok THEN
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);
ELSE
  level_pct := 0.0;
END_IF;

(* Dry-run protection: run only with operator command AND level above 10 %.
   At 10 % or below (or on sensor fault) the pump is stopped. *)
pump_run := run_cmd AND sensor_ok AND (level_pct > LOW_LIMIT);

END_FUNCTION_BLOCK
