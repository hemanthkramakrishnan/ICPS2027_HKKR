(* S07 - Blend ratio with zero-flow guard
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Two feed flows, FA and FB, are measured as raw counts 0 to 1023. The blend ratio FA divided by
   FB must stay between 0.40 and 0.60. Raise the ratio alarm when the ratio is outside that band.
   If FB is zero the ratio cannot be computed, so raise the ratio alarm.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-02    Time taken: 8 min
*)
FUNCTION_BLOCK BlendRatio
VAR_INPUT
  fa_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
  fb_raw : INT;  (* raw counts 0-1023, linear over the stated span *)
END_VAR
VAR_OUTPUT
  ratio_alarm : BOOL;
END_VAR
VAR CONSTANT
  raw_min : INT := 0;
  raw_max : INT := 1023;
  ratio_min : REAL := 0.4;
  ratio_max : REAL := 0.6;
END_VAR
VAR
  ratio_ab : REAL;
END_VAR

IF fb_raw <= 0 THEN
  ratio_alarm := TRUE;
  ratio_ab    := 0.0;
ELSE
  ratio_ab := INT_TO_REAL(fa_raw) / INT_TO_REAL(fb_raw);
  ratio_alarm := (ratio_ab < ratio_min) OR (ratio_ab > ratio_max);
END_IF;

END_FUNCTION_BLOCK
