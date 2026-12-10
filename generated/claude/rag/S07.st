FUNCTION_BLOCK BlendRatio
(*
  Blend ratio supervision FA / FB.
  Both feeds use the same linear raw span 0..1023 starting at zero flow,
  so the ratio of the raw counts equals the ratio of the engineering flows.
  The alarm is raised when:
    - FB = 0 (the ratio cannot be computed), or
    - a raw value is outside 0..1023 (invalid signal), or
    - the ratio is outside 0.40 .. 0.60 (limits inclusive = OK).
  Called once per scan (100 ms). The logic is purely combinational.
*)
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
  RATIO_LO  : REAL := 0.40;
  RATIO_HI  : REAL := 0.60;
END_VAR
VAR
  ratio     : REAL;
  raw_valid : BOOL;
END_VAR

(* validate raw signals *)
raw_valid := (fa_raw >= RAW_MIN) AND (fa_raw <= RAW_MAX)
         AND (fb_raw >= RAW_MIN) AND (fb_raw <= RAW_MAX);

IF NOT raw_valid THEN
  (* signal out of range: ratio not trustworthy *)
  ratio := 0.0;
  ratio_alarm := TRUE;
ELSIF fb_raw = 0 THEN
  (* division by zero: ratio cannot be computed *)
  ratio := 0.0;
  ratio_alarm := TRUE;
ELSE
  ratio := INT_TO_REAL(fa_raw) / INT_TO_REAL(fb_raw);
  ratio_alarm := (ratio < RATIO_LO) OR (ratio > RATIO_HI);
END_IF;

END_FUNCTION_BLOCK
