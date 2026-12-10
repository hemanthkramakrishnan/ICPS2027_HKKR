FUNCTION_BLOCK BlendRatio
(*
  Blend ratio monitor: FA / FB must remain within 0.40 .. 0.60 (inclusive).

  Assumptions (stated because the engineering span was not given):
    - Both flows use the same linear span with zero flow at 0 counts.
      The engineering-unit ratio FA/FB therefore equals fa_raw/fb_raw,
      and no scaling to engineering units is needed.
    - Raw values outside 0..1023 indicate a transmitter / input fault.
      In that case the ratio cannot be trusted, so the alarm is raised.

  The band check uses exact integer cross-multiplication. This avoids
  division and floating-point rounding at the 0.40 / 0.60 limits:
      0.40 <= FA/FB <= 0.60
        <=>  2*FB <= 5*FA <= 3*FB      (valid because FB > 0)

  The block has no time-dependent behaviour, so the 100 ms scan
  time does not affect the result.
*)
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR CONSTANT
  RAW_MIN : INT := 0;
  RAW_MAX : INT := 1023;
END_VAR
VAR
  fa_d     : DINT;
  fb_d     : DINT;
  in_range : BOOL;
  ratio_ok : BOOL;
END_VAR

(* Validate the raw inputs *)
in_range := (fa_raw >= RAW_MIN) AND (fa_raw <= RAW_MAX)
        AND (fb_raw >= RAW_MIN) AND (fb_raw <= RAW_MAX);

IF NOT in_range THEN
  (* Invalid signal: the ratio cannot be evaluated *)
  ratio_alarm := TRUE;
ELSIF fb_raw = 0 THEN
  (* Division by zero: the ratio cannot be computed *)
  ratio_alarm := TRUE;
ELSE
  fa_d := INT_TO_DINT(fa_raw);
  fb_d := INT_TO_DINT(fb_raw);

  (* 0.40 <= fa/fb  <=>  2*fb <= 5*fa
     fa/fb <= 0.60  <=>  5*fa <= 3*fb *)
  ratio_ok := ((5 * fa_d) >= (2 * fb_d)) AND ((5 * fa_d) <= (3 * fb_d));

  ratio_alarm := NOT ratio_ok;
END_IF;

END_FUNCTION_BLOCK
