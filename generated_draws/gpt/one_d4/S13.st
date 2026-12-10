FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  state      : INT := 0;  (* 0: locked, 1: ready, 2: waiting, 3: running *)
  first_left : BOOL := FALSE;
  elapsed    : TIME := T#0ms;
END_VAR

(* Both buttons must be observed released before each new attempt. *)
IF NOT left_pb AND NOT right_pb THEN
  state := 1;
  elapsed := T#0ms;
ELSE
  CASE state OF
    0:
      (* Remain locked until both buttons are released. *)
      state := 0;

    1:
      IF left_pb AND right_pb THEN
        state := 3;
      ELSE
        first_left := left_pb;
        elapsed := T#0ms;
        state := 2;
      END_IF;

    2:
      (* Exactly one call every 100 ms; accept up to and including 500 ms. *)
      elapsed := elapsed + T#100ms;

      IF (first_left AND NOT left_pb) OR
         (NOT first_left AND NOT right_pb) THEN
        state := 0;
      ELSIF left_pb AND right_pb AND (elapsed <= T#500ms) THEN
        state := 3;
      ELSIF elapsed >= T#500ms THEN
        state := 0;
      END_IF;

    3:
      IF NOT left_pb OR NOT right_pb THEN
        state := 0;
      END_IF;

    ELSE
      state := 0;
  END_CASE;
END_IF;

press_run := (state = 3) AND left_pb AND right_pb;

END_FUNCTION_BLOCK
