FUNCTION_BLOCK TwoHandControl
VAR_INPUT left_pb : BOOL; right_pb : BOOL; END_VAR
VAR_OUTPUT press_run : BOOL; END_VAR
VAR armed : BOOL := TRUE; expired : BOOL; win : TON; END_VAR
IF NOT left_pb AND NOT right_pb THEN armed := TRUE; expired := FALSE; END_IF;
win(IN := left_pb OR right_pb, PT := T#500ms);
IF win.Q AND NOT (left_pb AND right_pb) THEN expired := TRUE; END_IF;
IF left_pb AND right_pb THEN
  IF armed AND NOT expired THEN press_run := TRUE; armed := FALSE; END_IF;
ELSE press_run := FALSE; END_IF;
END_FUNCTION_BLOCK
