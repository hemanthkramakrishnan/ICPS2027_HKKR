FUNCTION_BLOCK TwoHandControl
VAR_INPUT
    left_pb : BOOL;
    right_pb : BOOL;
END_VAR
VAR_OUTPUT
    press_run : BOOL;
END_VAR
VAR
    state       : INT := 0;  (* 0: locked, 1: armed, 2: waiting, 3: running *)
    first_left  : BOOL := FALSE;
    wait_scans  : INT := 0;
END_VAR

(* Called every 100 ms: five scan intervals equal 0.5 seconds.
   Both buttons must be observed released before initial operation.
   Actual press safety requires a validated, safety-rated implementation. *)

IF NOT left_pb AND NOT right_pb THEN
    state := 1;
    wait_scans := 0;
ELSE
    CASE state OF
        0:  (* Locked until both buttons are released. *)
            state := 0;

        1:  (* Armed. *)
            IF left_pb AND right_pb THEN
                state := 3;
            ELSE
                first_left := left_pb;
                wait_scans := 0;
                state := 2;
            END_IF;

        2:  (* Waiting for the second button. *)
            wait_scans := wait_scans + 1;

            IF (first_left AND NOT left_pb)
                OR (NOT first_left AND NOT right_pb) THEN
                state := 0;
            ELSIF left_pb AND right_pb AND (wait_scans <= 5) THEN
                state := 3;
            ELSIF wait_scans >= 5 THEN
                state := 0;
            END_IF;

        3:  (* Running: either release stops the press this scan. *)
            IF NOT left_pb OR NOT right_pb THEN
                state := 0;
            END_IF;

        ELSE
            state := 0;
    END_CASE;
END_IF;

press_run := (state = 3) AND left_pb AND right_pb;

END_FUNCTION_BLOCK
