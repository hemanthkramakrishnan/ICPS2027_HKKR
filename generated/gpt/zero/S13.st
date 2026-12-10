FUNCTION_BLOCK TwoHandControl
VAR_INPUT
    left_pb : BOOL;
    right_pb : BOOL;
END_VAR
VAR_OUTPUT
    press_run : BOOL;
END_VAR
VAR
    (* 0: release required, 1: armed, 2: timing, 3: running *)
    state : USINT := 0;
    elapsed_scans : UINT := 0;
    first_left : BOOL := FALSE;
END_VAR

(* Both buttons must be observed released before arming. *)
IF NOT left_pb AND NOT right_pb THEN
    state := 1;
    elapsed_scans := 0;
ELSE
    CASE state OF
        0:
            (* Locked out until both buttons are released. *)

        1:
            IF left_pb AND right_pb THEN
                state := 3;
            ELSE
                first_left := left_pb;
                elapsed_scans := 0;
                state := 2;
            END_IF;

        2:
            (* Releasing the first button invalidates this attempt. *)
            IF (first_left AND NOT left_pb)
                OR (NOT first_left AND NOT right_pb) THEN
                state := 0;
            ELSE
                (* Five subsequent 100 ms scans equal 0.5 seconds. *)
                elapsed_scans := elapsed_scans + 1;

                IF left_pb AND right_pb AND (elapsed_scans <= 5) THEN
                    state := 3;
                ELSIF elapsed_scans >= 5 THEN
                    state := 0;
                END_IF;
            END_IF;

        3:
            IF NOT left_pb OR NOT right_pb THEN
                state := 0;
            END_IF;

        ELSE
            state := 0;
    END_CASE;
END_IF;

(* Drop the output in the same scan that a release is detected. *)
press_run := (state = 3) AND left_pb AND right_pb;

END_FUNCTION_BLOCK
