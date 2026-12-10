FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR
  fa : REAL;
  fb : REAL;
  ratio : REAL;
  inputs_valid : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN   : INT  := 0;
  RAW_MAX   : INT  := 1023;
  RATIO_LOW : REAL := 0.40;
  RATIO_HIGH: REAL := 0.60;
END_VAR

(* Both flows share the same linear 0-1023 scaling with a zero-based span,
   so the ratio of raw counts equals the ratio of engineering flows. *)

(* Validate raw signals: out-of-range counts indicate a faulty measurement *)
inputs_valid := (fa_raw >= RAW_MIN) AND (fa_raw <= RAW_MAX)
            AND (fb_raw >= RAW_MIN) AND (fb_raw <= RAW_MAX);

IF NOT inputs_valid THEN
  (* Cannot trust the ratio - fail safe *)
  ratio := 0.0;
  ratio_alarm := TRUE;
ELSIF fb_raw = 0 THEN
  (* Ratio cannot be computed - fail safe *)
  ratio := 0.0;
  ratio_alarm := TRUE;
ELSE
  fa := INT_TO_REAL(fa_raw);
  fb := INT_TO_REAL(fb_raw);
  ratio := fa / fb;
  ratio_alarm := (ratio < RATIO_LOW) OR (ratio > RATIO_HIGH);
END_IF;

END_FUNCTION_BLOCK
