FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb  : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  syncWindow  : TON;          (* 0.5 s window from the first button press *)
  armed       : BOOL := FALSE; (* TRUE only after both buttons have been released *)
  anyPressed  : BOOL;
  bothPressed : BOOL;
END_VAR

  anyPressed  := left_pb OR right_pb;
  bothPressed := left_pb AND right_pb;

  (* Re-arm only when both buttons are released.
     armed starts FALSE, so the buttons must also be released after power-up. *)
  IF NOT anyPressed THEN
    armed := TRUE;
  END_IF;

  (* The window starts when the first button is pressed. *)
  syncWindow(IN := anyPressed, PT := T#500ms);

  IF press_run THEN
    (* Stop immediately if either button is released. *)
    IF NOT bothPressed THEN
      press_run := FALSE;
      armed     := FALSE;   (* both buttons must be released before restart *)
    END_IF;
  ELSE
    IF armed AND bothPressed AND NOT syncWindow.Q THEN
      (* Both buttons were pressed within 0.5 s. *)
      press_run := TRUE;
      armed     := FALSE;
    ELSIF syncWindow.Q THEN
      (* The window expired without both buttons pressed: lock out. *)
      armed := FALSE;
    END_IF;
  END_IF;

END_FUNCTION_BLOCK
