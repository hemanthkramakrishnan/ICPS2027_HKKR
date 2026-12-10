FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb  : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  syncTimer : TON;          (* measures time since the first button was pressed *)
  armed     : BOOL := FALSE; (* TRUE only after both buttons have been released *)
END_VAR

  (* Timer runs while at least one button is pressed.
     Q becomes TRUE once 0.5 s have passed since the first press. *)
  syncTimer(IN := left_pb OR right_pb, PT := T#500ms);

  (* Re-arm only when both buttons are released *)
  IF NOT left_pb AND NOT right_pb THEN
    armed := TRUE;
  END_IF;

  IF press_run THEN
    (* Releasing either button stops the press immediately *)
    IF NOT (left_pb AND right_pb) THEN
      press_run := FALSE;
      armed     := FALSE;   (* both must be released before restart *)
    END_IF;
  ELSE
    IF armed AND left_pb AND right_pb THEN
      (* Both pressed: start only if within the 0.5 s window *)
      IF NOT syncTimer.Q THEN
        press_run := TRUE;
      END_IF;
      armed := FALSE;       (* attempt used up, valid or not *)
    ELSIF armed AND syncTimer.Q THEN
      (* Window expired with only one button pressed: lock out *)
      armed := FALSE;
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
