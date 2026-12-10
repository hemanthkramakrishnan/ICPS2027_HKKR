FUNCTION_BLOCK TwoHandControl
VAR_INPUT
    left_pb : BOOL;
    right_pb : BOOL;
END_VAR
VAR_OUTPUT
    press_run : BOOL := FALSE;
END_VAR
VAR
    state : INT := 0; (* 0: locked, 1: armed, 2: timing, 3: running *)
    first_left : BOOL := FALSE;
    elapsed : TIME := T#0ms;
END_VAR

(* Both buttons must be observed released before initial start or restart. *)
IF NOT left_pb AND NOT right_pb THEN
    state := 1;
    elapsed := T#0ms;
ELSE
    CASE state OF
        0:
            (* Locked until both buttons are released. *)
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
            (* Called once every 100 ms; first press was sampled at t = 0. *)
            elapsed := elapsed + T#100ms;

            IF (first_left AND NOT left_pb)
                OR (NOT first_left AND NOT right_pb) THEN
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

(* De-energize in the same scan that either release is detected. *)
press_run := (state = 3) AND left_pb AND right_pb;

END_FUNCTION_BLOCK
