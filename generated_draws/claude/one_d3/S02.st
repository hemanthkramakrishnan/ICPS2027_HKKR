FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  level_pct   : REAL;   (* scaled level 0.0 .. 100.0 % *)
  raw_valid   : BOOL;   (* raw value within transmitter span *)
  level_ok    : BOOL;   (* level strictly above dry-run limit *)
END_VAR
VAR CONSTANT
  RAW_MIN       : INT  := 0;
  RAW_MAX       : INT  := 1023;
  DRY_LIMIT_PCT : REAL := 10.0;
END_VAR

  (* Validate the raw signal: out-of-span counts indicate a transmitter
     or wiring fault -> treat as unsafe (fail-safe: pump off). *)
  raw_valid := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

  (* Linear scaling 0..1023 counts -> 0..100 % *)
  IF raw_valid THEN
    level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
                 / INT_TO_REAL(RAW_MAX - RAW_MIN);
  ELSE
    level_pct := 0.0;
  END_IF;

  (* Pump permitted only while level is ABOVE 10 %; at 10 % or below it must stop *)
  level_ok := raw_valid AND (level_pct > DRY_LIMIT_PCT);

  (* Pump runs only while operator command is on and level is OK *)
  pump_run := run_cmd AND level_ok;

END_FUNCTION_BLOCK
