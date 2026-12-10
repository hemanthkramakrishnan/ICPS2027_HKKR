FUNCTION_BLOCK LevelHysteresis
(*
  Fill valve FV-114 two-point (hysteresis) control for tank T-114.
  - Level transmitter: 0..1023 raw counts = 0..100 %
  - Level < 40 %  -> open fill valve
  - Level > 60 %  -> close fill valve
  - 40..60 %      -> hold previous valve state
  - Raw value outside 0..1023 is treated as a transmitter fault:
    the valve is driven closed (fail-safe against overfilling) and
    normal hysteresis resumes once the signal is valid again.
  Called once per scan (100 ms).
*)
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  LEVEL_LOW  : REAL := 40.0;   (* % - open below this level  *)
  LEVEL_HIGH : REAL := 60.0;   (* % - close above this level *)
END_VAR
VAR
  level_pct  : REAL;           (* scaled level in percent *)
  valve_state: BOOL := FALSE;  (* latched valve command, retained between scans *)
  sensor_ok  : BOOL;
END_VAR

(* Validate transmitter signal *)
sensor_ok := (level_raw >= RAW_MIN) AND (level_raw <= RAW_MAX);

IF sensor_ok THEN
  (* Linear scaling raw counts -> percent *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);

  (* Two-point control with hysteresis band *)
  IF level_pct < LEVEL_LOW THEN
    valve_state := TRUE;            (* level low  -> open  *)
  ELSIF level_pct > LEVEL_HIGH THEN
    valve_state := FALSE;           (* level high -> close *)
  END_IF;
  (* within 40..60 % : valve_state unchanged *)
ELSE
  (* Invalid signal: fail-safe close to prevent overfill *)
  valve_state := FALSE;
END_IF;

fill_valve := valve_state;

END_FUNCTION_BLOCK
