FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN    : INT  := 0;
  RAW_MAX    : INT  := 1023;
  (* Engineering span of each flow transmitter (zero-based, linear).
     Both assumed identical; adjust if the transmitters differ. *)
  FA_SPAN    : REAL := 1.0;
  FB_SPAN    : REAL := 1.0;
  RATIO_LOW  : REAL := 0.40;
  RATIO_HIGH : REAL := 0.60;
END_VAR
VAR
  fa_eng   : REAL;
  fb_eng   : REAL;
  ratio    : REAL;
  raw_ok   : BOOL;
END_VAR

  (* Validate raw signals: out-of-range counts indicate a signal fault *)
  raw_ok := (fa_raw >= RAW_MIN) AND (fa_raw <= RAW_MAX) AND
            (fb_raw >= RAW_MIN) AND (fb_raw <= RAW_MAX);

  IF NOT raw_ok THEN
    (* Cannot trust the measurement -> fail safe *)
    ratio_alarm := TRUE;
  ELSIF fb_raw <= RAW_MIN THEN
    (* FB is zero: ratio cannot be computed -> alarm *)
    ratio_alarm := TRUE;
  ELSE
    (* Linear scaling of raw counts to engineering units *)
    fa_eng := INT_TO_REAL(fa_raw - RAW_MIN) * FA_SPAN / INT_TO_REAL(RAW_MAX - RAW_MIN);
    fb_eng := INT_TO_REAL(fb_raw - RAW_MIN) * FB_SPAN / INT_TO_REAL(RAW_MAX - RAW_MIN);

    IF fb_eng <= 0.0 THEN
      ratio_alarm := TRUE;
    ELSE
      ratio := fa_eng / fb_eng;
      ratio_alarm := (ratio < RATIO_LOW) OR (ratio > RATIO_HIGH);
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
