FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  (* 0: locked, 1: ready, 2: left first, 3: right first, 4: running *)
  state : INT := 0;
  startWindow : TON;
END_VAR

startWindow(
  IN := ((state = 1) OR (state = 2) OR (state = 3))
        AND (left_pb OR right_pb),
  PT := T#500ms
);

IF NOT left_pb AND NOT right_pb THEN
  (* Both buttons must be released before arming. *)
  state := 1;
ELSE
  CASE state OF
    0:
      (* Remain locked until both buttons are released. *)
      state := 0;

    1:
      IF left_pb AND right_pb THEN
        state := 4;
      ELSIF left_pb THEN
        state := 2;
      ELSIF right_pb THEN
        state := 3;
      END_IF;

    2:
      IF NOT left_pb THEN
        state := 0;
      ELSIF right_pb THEN
        (* Accept the second button through the 500 ms scan. *)
        state := 4;
      ELSIF startWindow.Q THEN
        state := 0;
      END_IF;

    3:
      IF NOT right_pb THEN
        state := 0;
      ELSIF left_pb THEN
        (* Accept the second button through the 500 ms scan. *)
        state := 4;
      ELSIF startWindow.Q THEN
        state := 0;
      END_IF;

    4:
      IF NOT left_pb OR NOT right_pb THEN
        state := 0;
      END_IF;

    ELSE
      state := 0;
  END_CASE;
END_IF;

press_run := (state = 4) AND left_pb AND right_pb;

END_FUNCTION_BLOCK
