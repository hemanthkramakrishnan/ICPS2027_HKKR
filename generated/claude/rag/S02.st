FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  level_pct    : REAL;           (* scaled tank level in percent *)
  sensor_ok    : BOOL;           (* raw value within valid span *)
END_VAR
VAR CONSTANT
  RAW_MIN      : INT  := 0;
  RAW_MAX      : INT  := 1023;
  LEVEL_LOW    : REAL := 10.0;   (* dry-run protection limit in % *)
END_VAR

(* Validate raw signal: out-of-span counts are treated as a
   transmitter fault and force the pump off (fail-safe). *)
sensor_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

(* Linear scaling 0..1023 counts -> 0..100 % *)
IF sensor_ok THEN
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);
ELSE
  level_pct := 0.0;
END_IF;

(* Pump permitted only while operator command is on AND
   level is strictly above 10 %. At 10 % or below -> stop. *)
pump_run := run_cmd AND sensor_ok AND (level_pct > LEVEL_LOW);

END_FUNCTION_BLOCK
