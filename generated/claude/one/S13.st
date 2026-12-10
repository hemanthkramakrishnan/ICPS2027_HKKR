FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb  : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  window      : TON;   (* synchronisation window, starts at first button press *)
  armed       : BOOL;  (* TRUE only after both buttons have been released *)
  anyPressed  : BOOL;
  bothPressed : BOOL;
END_VAR

  anyPressed  := left_pb OR right_pb;
  bothPressed := left_pb AND right_pb;

  (* Window timer runs from the moment the first button is pressed *)
  window(IN := anyPressed, PT := T#500ms);

  (* Re-arm only when both buttons are released *)
  IF NOT anyPressed THEN
    armed := TRUE;
  END_IF;

  (* Start: both pressed, armed, and still within the 0.5 s window *)
  IF bothPressed AND armed AND NOT window.Q THEN
    press_run := TRUE;
    armed := FALSE;          (* consumed - a new start needs both released first *)
  END_IF;

  (* Window expired without a valid start: lock out until both released *)
  IF window.Q AND NOT press_run THEN
    armed := FALSE;
  END_IF;

  (* Stop immediately if either button is released *)
  IF NOT bothPressed THEN
    press_run := FALSE;
  END_IF;

END_FUNCTION_BLOCK
