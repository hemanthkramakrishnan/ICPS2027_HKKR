FUNCTION_BLOCK TwoHandControl
VAR_INPUT
    left_pb : BOOL;
    right_pb : BOOL;
END_VAR
VAR_OUTPUT
    press_run : BOOL;
END_VAR
VAR
    state : INT := 0;
    elapsed_scans : INT := 0;
END_VAR

(* States: 0 = locked, 1 = armed, 2 = left first,
           3 = right first, 4 = running.
   Each scan is 100 ms; five intervals equal 0.5 seconds.
   Startup requires both buttons to be released. *)

IF NOT left_pb AND NOT right_pb THEN
    state := 1;
    elapsed_scans := 0;
ELSE
    CASE state OF
        0:
            (* Remain locked until both buttons are released. *)
            state := 0;

        1:
            elapsed_scans := 0;
            IF left_pb AND right_pb THEN
                state := 4;
            ELSIF left_pb THEN
                state := 2;
            ELSIF right_pb THEN
                state := 3;
            END_IF;

        2:
            elapsed_scans := elapsed_scans + 1;
            IF NOT left_pb THEN
                state := 0;
            ELSIF right_pb AND (elapsed_scans <= 5) THEN
                state := 4;
            ELSIF elapsed_scans >= 5 THEN
                state := 0;
            END_IF;

        3:
            elapsed_scans := elapsed_scans + 1;
            IF NOT right_pb THEN
                state := 0;
            ELSIF left_pb AND (elapsed_scans <= 5) THEN
                state := 4;
            ELSIF elapsed_scans >= 5 THEN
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

(* Stop in the same scan in which either release is sampled. *)
press_run := (state = 4) AND left_pb AND right_pb;

(* Actual press protection requires safety-rated hardware and
   validated safety logic; this block alone is not a safety function. *)
END_FUNCTION_BLOCK
