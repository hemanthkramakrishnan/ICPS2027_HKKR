FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR
  fa_d      : DINT;   (* FA counts widened to avoid INT overflow *)
  fb_d      : DINT;   (* FB counts widened to avoid INT overflow *)
  raw_valid : BOOL;   (* both raw signals inside 0..1023 *)
END_VAR

(* Assumption: both transmitters share the same engineering span,
   linear from zero, so FA/FB in engineering units equals fa_raw/fb_raw.
   The band check is done in integer arithmetic to avoid division and
   floating-point boundary effects:
     0.40 <= FA/FB <= 0.60   <=>   40*FB <= 100*FA <= 60*FB   (for FB > 0) *)

fa_d := INT_TO_DINT(fa_raw);
fb_d := INT_TO_DINT(fb_raw);

(* Raw counts outside the valid range indicate a signal fault:
   the ratio cannot be trusted, so fail safe to alarm. *)
raw_valid := (fa_d >= 0) AND (fa_d <= 1023) AND
             (fb_d >= 0) AND (fb_d <= 1023);

IF NOT raw_valid THEN
  ratio_alarm := TRUE;
ELSIF fb_d = 0 THEN
  (* Ratio undefined with zero FB flow -> alarm *)
  ratio_alarm := TRUE;
ELSIF (fa_d * 100) < (fb_d * 40) THEN
  (* Ratio below 0.40 *)
  ratio_alarm := TRUE;
ELSIF (fa_d * 100) > (fb_d * 60) THEN
  (* Ratio above 0.60 *)
  ratio_alarm := TRUE;
ELSE
  ratio_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
