FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  level_pct    : REAL;          (* scaled tank level, 0..100 % *)
  sensor_ok    : BOOL;          (* raw value within valid span *)
  level_ok     : BOOL;          (* level strictly above dry-run limit *)
END_VAR
VAR CONSTANT
  RAW_MIN      : INT  := 0;
  RAW_MAX      : INT  := 1023;
  LOW_LIMIT    : REAL := 10.0;  (* % - pump must stop at or below this *)
END_VAR

(* Validate transmitter signal: anything outside the defined span is
   treated as a sensor fault and the pump is held off (fail-safe). *)
sensor_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

IF sensor_ok THEN
  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  level_pct := INT_TO_REAL(level_raw) * 100.0 / INT_TO_REAL(RAW_MAX);
ELSE
  level_pct := 0.0;
END_IF;

(* Dry-run protection: run permitted only while level is ABOVE 10 %.
   At 10 % or below (raw <= 102) the pump stops. *)
level_ok := sensor_ok AND (level_pct > LOW_LIMIT);

(* Pump output: operator command AND dry-run permissive.
   Evaluated every scan, so loss of either condition stops the pump
   within one 100 ms cycle. *)
pump_run := run_cmd AND level_ok;

END_FUNCTION_BLOCK
