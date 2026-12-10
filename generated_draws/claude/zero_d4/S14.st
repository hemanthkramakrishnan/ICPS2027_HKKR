FUNCTION_BLOCK LevelHysteresis
VAR_INPUT
  level_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  fill_valve : BOOL;
END_VAR
VAR
  level_pct : REAL;                 (* scaled level, 0.0 - 100.0 % *)
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  LOW_LIMIT  : REAL := 40.0;        (* open valve below this level *)
  HIGH_LIMIT : REAL := 60.0;        (* close valve above this level *)
END_VAR

(* Out-of-range raw value = transmitter fault (wire break, overrange).
   Fail safe: close the fill valve so the tank cannot be overfilled. *)
IF (level_raw < RAW_MIN) OR (level_raw > RAW_MAX) THEN
  fill_valve := FALSE;
ELSE
  (* Scale in REAL: raw * 100 would overflow a 16-bit INT *)
  level_pct := INT_TO_REAL(level_raw - RAW_MIN) * 100.0
               / INT_TO_REAL(RAW_MAX - RAW_MIN);

  (* Hysteresis: between 40 % and 60 % the output keeps its previous
     state, because FB outputs are retained between calls *)
  IF level_pct < LOW_LIMIT THEN
    fill_valve := TRUE;
  ELSIF level_pct > HIGH_LIMIT THEN
    fill_valve := FALSE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
