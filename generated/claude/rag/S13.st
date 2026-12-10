FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  tWindow  : TON;            (* synchronism window timer, 0.5 s *)
  armed    : BOOL := FALSE;  (* TRUE only after both buttons have been released *)
  anyPb    : BOOL;
  bothPb   : BOOL;
END_VAR

(*
  Two-hand control for press P-113.
  - Press may start only if both buttons are pressed within 0.5 s of each other.
  - Releasing either button stops the press immediately.
  - To restart, both buttons must first be released.
  - At power-up the block is not armed: buttons must be released first.
*)

anyPb  := left_pb OR right_pb;
bothPb := left_pb AND right_pb;

(* Window timer runs as long as at least one button is pressed *)
tWindow(IN := anyPb, PT := T#500ms);

(* Both buttons released: re-arm, press off *)
IF NOT anyPb THEN
  armed     := TRUE;
  press_run := FALSE;
END_IF;

(* Running: stop immediately if either button is released *)
IF press_run AND NOT bothPb THEN
  press_run := FALSE;
  armed     := FALSE;   (* both must be released before a new start *)
END_IF;

(* Start condition: both pressed, armed (i.e. within window) *)
IF NOT press_run AND bothPb AND armed THEN
  press_run := TRUE;
  armed     := FALSE;   (* consumed; a new start requires full release *)
END_IF;

(* Window expired with only one button pressed: lock out until both released *)
IF tWindow.Q AND NOT bothPb AND NOT press_run THEN
  armed := FALSE;
END_IF;

END_FUNCTION_BLOCK
