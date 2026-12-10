FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN   : INT  := 0;
  RAW_MAX   : INT  := 1023;
  (* Engineering spans (assumed 0-based, linear). The task gives no spans,
     so both are set equal. The ratio is then dimensionless.
     Adjust these if FA and FB have different ranges. *)
  FA_LO     : REAL := 0.0;
  FA_HI     : REAL := 100.0;
  FB_LO     : REAL := 0.0;
  FB_HI     : REAL := 100.0;
  RATIO_MIN : REAL := 0.40;
  RATIO_MAX : REAL := 0.60;
END_VAR
VAR
  fa_eng    : REAL;
  fb_eng    : REAL;
  ratio     : REAL;
  raw_fault : BOOL;
END_VAR

  (* Validate raw signals: out-of-range counts indicate a sensor/wiring fault *)
  raw_fault := (fa_raw < RAW_MIN) OR (fa_raw > RAW_MAX) OR
               (fb_raw < RAW_MIN) OR (fb_raw > RAW_MAX);

  IF raw_fault THEN
    ratio_alarm := TRUE;           (* cannot trust the measurement *)
  ELSE
    (* Linear scaling of raw counts to engineering units *)
    fa_eng := FA_LO + (INT_TO_REAL(fa_raw - RAW_MIN) / INT_TO_REAL(RAW_MAX - RAW_MIN)) * (FA_HI - FA_LO);
    fb_eng := FB_LO + (INT_TO_REAL(fb_raw - RAW_MIN) / INT_TO_REAL(RAW_MAX - RAW_MIN)) * (FB_HI - FB_LO);

    IF fb_eng <= 0.0 THEN
      (* FB zero: ratio cannot be computed -> alarm, no division performed *)
      ratio := 0.0;
      ratio_alarm := TRUE;
    ELSE
      ratio := fa_eng / fb_eng;
      ratio_alarm := (ratio < RATIO_MIN) OR (ratio > RATIO_MAX);
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
