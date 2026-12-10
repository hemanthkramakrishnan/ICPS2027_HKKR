FUNCTION_BLOCK TwoHandControl
VAR_INPUT
    left_pb : BOOL;
    right_pb : BOOL;
END_VAR
VAR_OUTPUT
    press_run : BOOL;
END_VAR
VAR
    state : INT := 0; (* 0: locked, 1: ready, 2: timing, 3: running *)
    elapsed_scans : INT := 0;
    first_left : BOOL := FALSE;
END_VAR

(* Both buttons must be observed released, including after startup. *)
IF NOT left_pb AND NOT right_pb THEN
    state := 1;
    elapsed_scans := 0;
ELSE
    CASE state OF
        0:
            (* Locked until both buttons are released. *)

        1:
            IF left_pb AND right_pb THEN
                state := 3;
            ELSE
                first_left := left_pb;
                elapsed_scans := 0;
                state := 2;
            END_IF;

        2:
            (* Five scan intervals = 500 ms; the boundary is inclusive. *)
            elapsed_scans := elapsed_scans + 1;

            IF (first_left AND NOT left_pb)
                OR (NOT first_left AND NOT right_pb) THEN
                state := 0;
            ELSIF left_pb AND right_pb AND (elapsed_scans <= 5) THEN
                state := 3;
            ELSIF elapsed_scans >= 5 THEN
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
