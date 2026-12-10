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
  (* Engineering span of each transmitter. The task gives no span, so both
     are assumed zero-based with equal full scale. Set these if they differ. *)
  FA_ZERO    : REAL := 0.0;
  FA_FULL    : REAL := 1.0;
  FB_ZERO    : REAL := 0.0;
  FB_FULL    : REAL := 1.0;
  RATIO_LOW  : REAL := 0.40;
  RATIO_HIGH : REAL := 0.60;
  FB_MIN     : REAL := 1.0E-6;  (* below this FB is treated as zero *)
END_VAR
VAR
  fa_eng    : REAL;
  fb_eng    : REAL;
  ratio     : REAL;
  raw_valid : BOOL;
END_VAR

  (* Validate raw signals. Out-of-range counts mean a bad signal, so the
     ratio cannot be trusted. *)
  raw_valid := (fa_raw >= RAW_MIN) AND (fa_raw <= RAW_MAX) AND
               (fb_raw >= RAW_MIN) AND (fb_raw <= RAW_MAX);

  IF NOT raw_valid THEN
    ratio_alarm := TRUE;
  ELSE
    (* Linear scaling of raw counts to engineering units *)
    fa_eng := FA_ZERO + (INT_TO_REAL(fa_raw - RAW_MIN) / INT_TO_REAL(RAW_MAX - RAW_MIN))
                        * (FA_FULL - FA_ZERO);
    fb_eng := FB_ZERO + (INT_TO_REAL(fb_raw - RAW_MIN) / INT_TO_REAL(RAW_MAX - RAW_MIN))
                        * (FB_FULL - FB_ZERO);

    IF fb_eng <= FB_MIN THEN
      (* FB zero: ratio cannot be computed. Avoid the division and alarm. *)
      ratio_alarm := TRUE;
    ELSE
      ratio := fa_eng / fb_eng;
      ratio_alarm := (ratio < RATIO_LOW) OR (ratio > RATIO_HIGH);
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
