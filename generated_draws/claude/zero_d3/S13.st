FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  tSync     : TON;            (* measures time since first button was pressed *)
  armed     : BOOL := FALSE;  (* TRUE only after both buttons have been released *)
  bothPress : BOOL;
  anyPress  : BOOL;
END_VAR
VAR CONSTANT
  SYNC_TIME : TIME := T#500ms;
END_VAR

bothPress := left_pb AND right_pb;
anyPress  := left_pb OR right_pb;

(* Synchronisation timer: runs while at least one button is pressed *)
tSync(IN := anyPress, PT := SYNC_TIME);

(* Re-arm only when both buttons are released *)
IF NOT anyPress THEN
  armed := TRUE;
END_IF;

IF press_run THEN
  (* Running: stop immediately if either button is released *)
  IF NOT bothPress THEN
    press_run := FALSE;
    armed := FALSE;   (* both must be released before a new start *)
  END_IF;
ELSE
  IF armed THEN
    IF bothPress THEN
      (* Both pressed: start only if within the synchronisation time *)
      IF tSync.ET <= SYNC_TIME THEN
        press_run := TRUE;
      END_IF;
      armed := FALSE;  (* consume the arm in any case *)
    ELSIF anyPress AND (tSync.ET >= SYNC_TIME) THEN
      (* Only one button held and time window expired: lock out *)
      armed := FALSE;
    END_IF;
  END_IF;
END_IF;

END_FUNCTION_BLOCK
