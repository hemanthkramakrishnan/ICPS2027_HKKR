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
  (* No engineering span was specified, so both flows are assumed to
     share the same zero-based span. Adjust these if the transmitters
     are ranged differently. *)
  FA_EU_MIN  : REAL := 0.0;
  FA_EU_MAX  : REAL := 1023.0;
  FB_EU_MIN  : REAL := 0.0;
  FB_EU_MAX  : REAL := 1023.0;
  RATIO_LO   : REAL := 0.40;
  RATIO_HI   : REAL := 0.60;
END_VAR
VAR
  fa_eu      : REAL;
  fb_eu      : REAL;
  ratio      : REAL;
  raw_valid  : BOOL;
END_VAR

(* Validate raw signals. Out-of-range counts indicate a faulty signal,
   so the alarm is forced (fail-safe). *)
raw_valid := (fa_raw >= RAW_MIN) AND (fa_raw <= RAW_MAX) AND
             (fb_raw >= RAW_MIN) AND (fb_raw <= RAW_MAX);

IF NOT raw_valid THEN
  ratio := 0.0;
  ratio_alarm := TRUE;
ELSE
  (* Linear scaling raw -> engineering units *)
  fa_eu := FA_EU_MIN + (INT_TO_REAL(fa_raw - RAW_MIN) / INT_TO_REAL(RAW_MAX - RAW_MIN))
           * (FA_EU_MAX - FA_EU_MIN);
  fb_eu := FB_EU_MIN + (INT_TO_REAL(fb_raw - RAW_MIN) / INT_TO_REAL(RAW_MAX - RAW_MIN))
           * (FB_EU_MAX - FB_EU_MIN);

  IF fb_eu <= 0.0 THEN
    (* Ratio cannot be computed when FB is zero *)
    ratio := 0.0;
    ratio_alarm := TRUE;
  ELSE
    ratio := fa_eu / fb_eu;
    ratio_alarm := (ratio < RATIO_LO) OR (ratio > RATIO_HI);
  END_IF;
END_IF;

END_FUNCTION_BLOCK
