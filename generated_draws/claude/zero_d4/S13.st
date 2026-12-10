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

(* Synchronisation timer: runs while armed and at least one button is pressed *)
syncTimer(IN := armed AND (left_pb OR right_pb), PT := T#500MS);

IF NOT left_pb AND NOT right_pb THEN
  (* Both buttons released: stop and re-arm for a new start *)
  press_run := FALSE;
  armed := TRUE;

ELSIF press_run THEN
  (* Running: any release stops immediately, re-arm only after full release *)
  IF NOT (left_pb AND right_pb) THEN
    press_run := FALSE;
    armed := FALSE;
  END_IF;

ELSIF armed THEN
  (* Waiting for start: both must be pressed within 0.5 s of each other *)
  IF left_pb AND right_pb AND NOT syncTimer.Q THEN
    press_run := TRUE;
  ELSIF syncTimer.Q THEN
    (* Time window exceeded: lock out until both buttons released *)
    armed := FALSE;
    press_run := FALSE;
  END_IF;

ELSE
  (* Not armed: remain stopped *)
  press_run := FALSE;
END_IF;

END_FUNCTION_BLOCK
