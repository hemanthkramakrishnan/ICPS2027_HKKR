FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  syncTimer : TON;              (* measures time since first button was pressed *)
  armed     : BOOL := FALSE;    (* TRUE only after both buttons have been released *)
END_VAR
VAR CONSTANT
  SYNC_TIME : TIME := T#500ms;  (* max. allowed delay between both buttons *)
  TMR_MAX   : TIME := T#24h;    (* long preset so ET keeps counting past SYNC_TIME *)
END_VAR

(* Timer runs as long as at least one button is pressed; resets when both released *)
syncTimer(IN := left_pb OR right_pb, PT := TMR_MAX);

IF NOT left_pb AND NOT right_pb THEN
  (* Both released: stop press and re-arm for next start *)
  press_run := FALSE;
  armed := TRUE;

ELSIF left_pb AND right_pb THEN
  IF press_run THEN
    (* keep running while both buttons are held *)
    press_run := TRUE;
  ELSIF armed AND (syncTimer.ET <= SYNC_TIME) THEN
    (* both pressed within 0.5 s of each other -> start *)
    press_run := TRUE;
    armed := FALSE;
  ELSE
    (* synchronisation time exceeded or not re-armed -> lock out *)
    press_run := FALSE;
    armed := FALSE;
  END_IF;

ELSE
  (* Exactly one button pressed *)
  IF press_run THEN
    (* one button released during operation -> stop immediately, lock out *)
    press_run := FALSE;
    armed := FALSE;
  ELSIF syncTimer.ET > SYNC_TIME THEN
    (* second button not pressed within 0.5 s -> lock out until both released *)
    armed := FALSE;
  END_IF;
  press_run := FALSE;
END_IF;

END_FUNCTION_BLOCK
