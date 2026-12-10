FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb  : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  syncWindow   : TON;           (* measures time since first button was pressed *)
  armed        : BOOL := FALSE; (* TRUE only after both buttons have been released *)
  anyPressed   : BOOL;
  bothPressed  : BOOL;
  bothReleased : BOOL;
END_VAR

  anyPressed   := left_pb OR right_pb;
  bothPressed  := left_pb AND right_pb;
  bothReleased := NOT left_pb AND NOT right_pb;

  (* Re-arm only when both buttons are released *)
  IF bothReleased THEN
    armed := TRUE;
  END_IF;

  (* Synchronisation window starts with the first pressed button *)
  syncWindow(IN := anyPressed, PT := T#500ms);

  IF bothPressed THEN
    IF armed THEN
      (* Start only if the second button came within 0.5 s *)
      IF NOT syncWindow.Q THEN
        press_run := TRUE;
      END_IF;
      (* One attempt per release cycle: success or failure, re-arm requires full release *)
      armed := FALSE;
    END_IF;
  ELSE
    (* Either button released -> stop immediately *)
    press_run := FALSE;
  END_IF;

END_FUNCTION_BLOCK
