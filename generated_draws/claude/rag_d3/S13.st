FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  armed     : BOOL := FALSE;   (* TRUE only after both buttons have been released *)
  anyPb     : BOOL;
  bothPb    : BOOL;
  syncTimer : TON;             (* 0.5 s synchronism window *)
END_VAR

(*
  Two-hand control for press P-113.
  - The press starts only if both buttons are pressed within 0.5 s of each other.
  - If either button is released, the press stops immediately.
  - To start again, both buttons must first be released.
  - A start is also blocked after power-up until both buttons have been released.
  - If the 0.5 s window expires, the block disarms and waits for a full release.
*)

anyPb  := left_pb OR right_pb;
bothPb := left_pb AND right_pb;

(* Both buttons released: re-arm and make sure the press is stopped *)
IF NOT anyPb THEN
  armed := TRUE;
  press_run := FALSE;
END_IF;

(* The synchronism window starts with the first button pressed while armed *)
syncTimer(IN := anyPb AND armed, PT := T#500ms);

IF press_run THEN
  (* Running: stop immediately if either button is released *)
  IF NOT bothPb THEN
    press_run := FALSE;
  END_IF;
ELSIF armed THEN
  IF bothPb AND NOT syncTimer.Q THEN
    (* Both buttons pressed within the 0.5 s window: start *)
    press_run := TRUE;
    armed := FALSE;          (* a new start requires a full release first *)
  ELSIF syncTimer.Q THEN
    (* Window expired before the second button was pressed: lock out *)
    armed := FALSE;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
