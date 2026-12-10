FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN   : DINT := 0;
  RAW_MAX   : DINT := 1023;
  RATIO_LO_PCT : DINT := 40;   (* 0.40 expressed in percent *)
  RATIO_HI_PCT : DINT := 60;   (* 0.60 expressed in percent *)
END_VAR
VAR
  fa : DINT;
  fb : DINT;
END_VAR

(*
  Both flows share the same linear zero-based span (0..1023 counts),
  so FA/FB in engineering units equals fa_raw/fb_raw.
  The comparison is done by cross-multiplication in integer arithmetic,
  which avoids division and floating-point rounding at the band limits:
      0.40 <= FA/FB <= 0.60   <=>   40*FB <= 100*FA <= 60*FB   (FB > 0)
  Band limits themselves are treated as acceptable (inclusive).
*)

fa := INT_TO_DINT(fa_raw);
fb := INT_TO_DINT(fb_raw);

IF (fa < RAW_MIN) OR (fa > RAW_MAX) OR (fb < RAW_MIN) OR (fb > RAW_MAX) THEN
  (* invalid raw signal - ratio cannot be trusted, fail safe *)
  ratio_alarm := TRUE;
ELSIF fb <= 0 THEN
  (* FB is zero - ratio cannot be computed *)
  ratio_alarm := TRUE;
ELSIF (fa * 100) < (RATIO_LO_PCT * fb) THEN
  (* ratio below 0.40 *)
  ratio_alarm := TRUE;
ELSIF (fa * 100) > (RATIO_HI_PCT * fb) THEN
  (* ratio above 0.60 *)
  ratio_alarm := TRUE;
ELSE
  ratio_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
