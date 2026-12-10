FUNCTION_BLOCK BlendRatio
(* Ratio alarm for blend FA/FB.
   Assumption: FA and FB share the same linear span with a zero offset
   (0 counts = 0 flow, 1023 counts = full scale). Under that assumption
   the scale factor cancels, so FA/FB = fa_raw/fb_raw.
   The band 0.40 <= FA/FB <= 0.60 is checked with exact integer
   cross-multiplication. This avoids division by zero and REAL rounding
   at the band limits:
     ratio < 0.40  <=>  10*FA < 4*FB
     ratio > 0.60  <=>  10*FA > 6*FB      (valid because FB > 0)
   Raw values outside 0..1023 are treated as a signal fault and also
   raise the alarm, because the ratio would not be trustworthy. *)
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR
  fa      : DINT;
  fb      : DINT;
  sigFault : BOOL;
  fbZero   : BOOL;
  ratioLow : BOOL;
  ratioHigh: BOOL;
END_VAR

  fa := INT_TO_DINT(fa_raw);
  fb := INT_TO_DINT(fb_raw);

  (* Raw signal plausibility *)
  sigFault := (fa < 0) OR (fa > 1023) OR (fb < 0) OR (fb > 1023);

  (* FB zero: ratio cannot be computed *)
  fbZero := (fb <= 0);

  IF sigFault OR fbZero THEN
    ratioLow  := FALSE;
    ratioHigh := FALSE;
    ratio_alarm := TRUE;
  ELSE
    ratioLow  := (10 * fa) < (4 * fb);   (* FA/FB < 0.40 *)
    ratioHigh := (10 * fa) > (6 * fb);   (* FA/FB > 0.60 *)
    ratio_alarm := ratioLow OR ratioHigh;
  END_IF;

END_FUNCTION_BLOCK
