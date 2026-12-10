FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  syncTimer : TON;       (* measures time since the first button was pressed *)
  armed     : BOOL := FALSE; (* TRUE only after both buttons have been released *)
END_VAR

(* Re-arm only when both buttons are released.
   armed starts FALSE so buttons held at power-up cannot start the press. *)
IF NOT left_pb AND NOT right_pb THEN
  armed := TRUE;
END_IF;

(* Timer runs while at least one button is held.
   It resets only when both buttons are released. *)
syncTimer(IN := left_pb OR right_pb, PT := T#500ms);

(* Start condition: both pressed, sequence armed, and the second button
   was pressed before the 0.5 s window expired. *)
IF armed AND left_pb AND right_pb AND NOT syncTimer.Q THEN
  press_run := TRUE;
  armed := FALSE;   (* consume the start; both buttons must be released to start again *)
END_IF;

(* If the window expired before both buttons were pressed, block the start
   until both buttons are released. *)
IF syncTimer.Q AND NOT press_run THEN
  armed := FALSE;
END_IF;

(* Immediate stop if either button is released. *)
IF NOT left_pb OR NOT right_pb THEN
  press_run := FALSE;
END_IF;

END_FUNCTION_BLOCK
