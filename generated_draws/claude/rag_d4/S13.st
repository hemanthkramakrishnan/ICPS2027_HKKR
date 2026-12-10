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
  syncTimer : TON;             (* measures time since first button was pressed *)
END_VAR

(* Timer runs as long as at least one button is pressed.
   ET = time elapsed since the first button went down. *)
syncTimer(IN := left_pb OR right_pb, PT := T#10s);

IF NOT left_pb AND NOT right_pb THEN
  (* both released: stop and re-arm *)
  press_run := FALSE;
  armed := TRUE;

ELSIF left_pb AND right_pb THEN
  IF press_run THEN
    (* keep running while both are held *)
    press_run := TRUE;
  ELSIF armed AND (syncTimer.ET <= T#500ms) THEN
    (* both pressed within 0.5 s of each other *)
    press_run := TRUE;
    armed := FALSE;
  ELSE
    (* too late or not re-armed: block until both released *)
    press_run := FALSE;
    armed := FALSE;
  END_IF;

ELSE
  (* exactly one button pressed *)
  IF press_run THEN
    (* one button released during operation: stop immediately, require full release *)
    press_run := FALSE;
    armed := FALSE;
  ELSIF syncTimer.ET > T#500ms THEN
    (* waiting time for second button exceeded *)
    armed := FALSE;
  END_IF;
  press_run := FALSE;
END_IF;

END_FUNCTION_BLOCK
