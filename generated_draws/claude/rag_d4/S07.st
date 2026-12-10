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
  RATIO_LO_PCT : DINT := 40;   (* 0.40 expressed in percent *)
  RATIO_HI_PCT : DINT := 60;   (* 0.60 expressed in percent *)
END_VAR
VAR
  fa_d   : DINT;
  fb_d   : DINT;
  fa_100 : DINT;
  fb_lo  : DINT;
  fb_hi  : DINT;
  ratio  : REAL;   (* informational: FA/FB, 0.0 when not computable *)
END_VAR

(*
  Both flows share the same linear 0..1023 span, so the ratio of
  engineering values equals the ratio of the raw counts.
  The band check is done in exact integer arithmetic:
      0.40 <= FA/FB <= 0.60   <=>   40*FB <= 100*FA <= 60*FB   (FB > 0)
  This avoids floating point rounding at the band limits.
*)

(* Out-of-range raw signals indicate a measurement fault -> alarm *)
IF (fa_raw < RAW_MIN) OR (fa_raw > RAW_MAX) OR
   (fb_raw < RAW_MIN) OR (fb_raw > RAW_MAX) THEN
  ratio := 0.0;
  ratio_alarm := TRUE;

(* FB = 0: ratio cannot be computed -> alarm *)
ELSIF fb_raw = 0 THEN
  ratio := 0.0;
  ratio_alarm := TRUE;

ELSE
  fa_d := INT_TO_DINT(fa_raw);
  fb_d := INT_TO_DINT(fb_raw);

  fa_100 := fa_d * 100;
  fb_lo  := fb_d * RATIO_LO_PCT;
  fb_hi  := fb_d * RATIO_HI_PCT;

  ratio := DINT_TO_REAL(fa_d) / DINT_TO_REAL(fb_d);

  ratio_alarm := (fa_100 < fb_lo) OR (fa_100 > fb_hi);
END_IF;

END_FUNCTION_BLOCK
