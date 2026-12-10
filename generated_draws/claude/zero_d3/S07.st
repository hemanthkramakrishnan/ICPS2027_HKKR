FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR
  fa_val   : REAL;
  fb_val   : REAL;
  ratio    : REAL;
  input_ok : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN   : INT  := 0;
  RAW_MAX   : INT  := 1023;
  RATIO_LO  : REAL := 0.40;
  RATIO_HI  : REAL := 0.60;
END_VAR

(* Assumption: FA and FB share the same zero-based linear span, so the
   ratio of raw counts equals the ratio of engineering flows. If the
   spans differ, scale each input to engineering units before dividing. *)

(* Validate raw inputs: values outside 0..1023 indicate a sensor or
   wiring fault, so the ratio is treated as not computable (fail-safe). *)
input_ok := (fa_raw >= RAW_MIN) AND (fa_raw <= RAW_MAX) AND
            (fb_raw >= RAW_MIN) AND (fb_raw <= RAW_MAX);

IF NOT input_ok THEN
  ratio_alarm := TRUE;
ELSIF fb_raw = 0 THEN
  (* Division by zero: ratio cannot be computed -> alarm *)
  ratio_alarm := TRUE;
ELSE
  fa_val := INT_TO_REAL(fa_raw);
  fb_val := INT_TO_REAL(fb_raw);
  ratio  := fa_val / fb_val;

  (* Band 0.40 .. 0.60 inclusive is acceptable *)
  ratio_alarm := (ratio < RATIO_LO) OR (ratio > RATIO_HI);
END_IF;

END_FUNCTION_BLOCK
