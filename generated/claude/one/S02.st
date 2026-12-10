FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd   : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  level_pct    : REAL;   (* scaled tank level in % *)
  sensor_ok    : BOOL;   (* raw value within valid span *)
  level_ok     : BOOL;   (* level strictly above dry-run limit *)
END_VAR
VAR CONSTANT
  RAW_MIN      : INT  := 0;
  RAW_MAX      : INT  := 1023;
  PCT_SPAN     : REAL := 100.0;
  LOW_LIMIT    : REAL := 10.0;   (* dry-run protection limit in % *)
END_VAR

  (* Validate the raw signal; out-of-range counts are treated as a sensor fault *)
  sensor_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  IF sensor_ok THEN
    level_pct := INT_TO_REAL(level_raw - RAW_MIN) * PCT_SPAN
                 / INT_TO_REAL(RAW_MAX - RAW_MIN);
  ELSE
    level_pct := 0.0;  (* fail-safe: assume empty on invalid signal *)
  END_IF;

  (* Level must be strictly above 10 %; at or below 10 % the pump stops *)
  level_ok := sensor_ok AND (level_pct > LOW_LIMIT);

  (* Pump runs only while commanded AND level is sufficient *)
  pump_run := run_cmd AND level_ok;

END_FUNCTION_BLOCK
