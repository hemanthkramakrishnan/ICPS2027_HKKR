FUNCTION_BLOCK TwoHandControl
VAR_INPUT
    left_pb : BOOL;
    right_pb : BOOL;
END_VAR
VAR_OUTPUT
    press_run : BOOL;
END_VAR
VAR
    state : INT := 0; (* 0: locked, 1: ready, 2: waiting, 3: running *)
    elapsed_scans : INT := 0;
    first_left : BOOL := FALSE;
END_VAR

(* Fixed scan period: 100 ms; five intervals equal 0.5 seconds.
   Functional logic only; press safeguarding requires safety-rated implementation. *)

press_run := FALSE;

IF NOT left_pb AND NOT right_pb THEN
    (* Both buttons released: permit a new attempt. *)
    state := 1;
    elapsed_scans := 0;
ELSE
    CASE state OF
        0:
            (* Locked until both buttons have been released. *)
            state := 0;

        1:
            IF left_pb AND right_pb THEN
                press_run := TRUE;
                state := 3;
            ELSE
                first_left := left_pb;
                elapsed_scans := 0;
                state := 2;
            END_IF;

        2:
            elapsed_scans := elapsed_scans + 1;

            IF (first_left AND NOT left_pb)
                OR (NOT first_left AND NOT right_pb) THEN
                (* Releasing the first button invalidates this attempt. *)
                state := 0;
            ELSIF left_pb AND right_pb AND (elapsed_scans <= 5) THEN
                (* Accept the second button at or before 0.5 seconds. *)
                press_run := TRUE;
                state := 3;
            ELSIF elapsed_scans >= 5 THEN
                state := 0;
            END_IF;

        3:
            IF left_pb AND right_pb THEN
                press_run := TRUE;
            ELSE
                (* Stop in the scan that detects either release. *)
                state := 0;
            END_IF;

        ELSE
            state := 0;
    END_CASE;
END_IF;

END_FUNCTION_BLOCK
