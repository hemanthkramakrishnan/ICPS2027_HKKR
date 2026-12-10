FUNCTION_BLOCK PumpDryRun
VAR_INPUT
  run_cmd   : BOOL;
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN       : INT  := 0;
  RAW_MAX       : INT  := 1023;
  LEVEL_MIN_PCT : REAL := 10.0;   (* dry-run protection limit *)
END_VAR
VAR
  level_pct    : REAL;            (* scaled level 0..100 % *)
  signal_ok    : BOOL;            (* raw value within valid span *)
  level_ok     : BOOL;            (* level strictly above 10 % *)
END_VAR

  (* Validate the transmitter signal. An out-of-range value is treated
     as a faulty measurement, so the pump is stopped (fail-safe). *)
  signal_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

  (* Linear scaling: 0..1023 counts -> 0..100 % *)
  IF signal_ok THEN
    level_pct := INT_TO_REAL(level_raw) * 100.0 / INT_TO_REAL(RAW_MAX);
  ELSE
    level_pct := 0.0;
  END_IF;

  (* Pump allowed only while level is above 10 %.
     At 10 % or below the pump must stop. *)
  level_ok := signal_ok AND (level_pct > LEVEL_MIN_PCT);

  (* Pump runs only while the operator command is on AND level is OK. *)
  pump_run := run_cmd AND level_ok;

END_FUNCTION_BLOCK
