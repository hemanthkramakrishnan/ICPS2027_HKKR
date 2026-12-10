FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  level_pct   : REAL;   (* scaled tank level, 0..100 % *)
  level_valid : BOOL;   (* raw signal within the transmitter span *)
  level_ok    : BOOL;   (* level strictly above the dry-run limit *)
END_VAR
VAR CONSTANT
  RAW_MIN      : INT  := 0;
  RAW_MAX      : INT  := 1023;
  PCT_SPAN     : REAL := 100.0;
  DRY_RUN_LIM  : REAL := 10.0;   (* % - pump must stop at or below this *)
END_VAR

  (* Validate the raw signal: anything outside 0..1023 is treated as a
     transmitter fault and the pump is not allowed to run (fail-safe). *)
  level_valid := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

  IF level_valid THEN
    (* Linear scaling done in REAL to avoid INT overflow/truncation *)
    level_pct := INT_TO_REAL(level_raw - RAW_MIN) * PCT_SPAN
                 / INT_TO_REAL(RAW_MAX - RAW_MIN);
  ELSE
    level_pct := 0.0;
  END_IF;

  (* Strictly above 10 %: at exactly 10 % or below the pump must stop *)
  level_ok := level_valid AND (level_pct > DRY_RUN_LIM);

  (* Permissive logic evaluated every scan: pump runs only while both
     the operator command and the level permissive are true *)
  pump_run := run_cmd AND level_ok;

END_FUNCTION_BLOCK
