FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  syncTimer : TON;          (* Measures time since the first button was pressed *)
  armed     : BOOL := FALSE; (* TRUE only after both buttons have been released *)
  runLatch  : BOOL := FALSE; (* Internal run state *)
END_VAR

(* Synchronization timer: runs while at least one button is pressed.
   It resets only when both buttons are released. *)
syncTimer(IN := left_pb OR right_pb, PT := T#500ms);

(* Re-arm only when both buttons are released *)
IF NOT left_pb AND NOT right_pb THEN
  armed := TRUE;
  runLatch := FALSE;
END_IF;

(* Start condition: armed, both pressed, and still inside the 0.5 s window *)
IF armed AND left_pb AND right_pb AND NOT syncTimer.Q THEN
  runLatch := TRUE;
  armed := FALSE;  (* Consume the arm; a new start requires releasing both buttons *)
END_IF;

(* Window expired without both buttons pressed -> disarm until both released *)
IF armed AND syncTimer.Q THEN
  armed := FALSE;
END_IF;

(* Immediate stop if either button is released *)
IF NOT left_pb OR NOT right_pb THEN
  runLatch := FALSE;
END_IF;

press_run := runLatch;

END_FUNCTION_BLOCK
