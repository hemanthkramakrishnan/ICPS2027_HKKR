FUNCTION_BLOCK TwoHandControl
VAR_INPUT
    left_pb : BOOL;
    right_pb : BOOL;
END_VAR
VAR_OUTPUT
    press_run : BOOL;
END_VAR
VAR
    state : INT := 0;          (* 0=idle, 1=left first, 2=right first, 3=running, 4=wait release *)
    timer : INT := 0;
    timeout_scans : INT := 5;  (* 5 scans x 100 ms = 500 ms *)
END_VAR

CASE state OF
    0:  (* Idle: both buttons are released *)
        press_run := FALSE;
        timer := 0;

        IF left_pb AND right_pb THEN
            state := 3;
            press_run := TRUE;
        ELSIF left_pb THEN
            state := 1;
        ELSIF right_pb THEN
            state := 2;
        END_IF;

    1:  (* Left button pressed first, waiting for right button *)
        press_run := FALSE;

        IF left_pb AND right_pb THEN
            state := 3;
            press_run := TRUE;
        ELSIF NOT left_pb THEN
            IF right_pb THEN
                state := 4;
            ELSE
                state := 0;
            END_IF;
        ELSE
            timer := timer + 1;
            IF timer >= timeout_scans THEN
                state := 4;
            END_IF;
        END_IF;

    2:  (* Right button pressed first, waiting for left button *)
        press_run := FALSE;

        IF left_pb AND right_pb THEN
            state := 3;
            press_run := TRUE;
        ELSIF NOT right_pb THEN
            IF left_pb THEN
                state := 4;
            ELSE
                state := 0;
            END_IF;
        ELSE
            timer := timer + 1;
            IF timer >= timeout_scans THEN
                state := 4;
            END_IF;
        END_IF;

    3:  (* Press running *)
        IF left_pb AND right_pb THEN
            press_run := TRUE;
        ELSE
            press_run := FALSE;
            IF NOT left_pb AND NOT right_pb THEN
                state := 0;
            ELSE
                state := 4;
            END_IF;
        END_IF;

    4:  (* Wait until both buttons are released *)
        press_run := FALSE;

        IF NOT left_pb AND NOT right_pb THEN
            state := 0;
        END_IF;

ELSE
    state := 0;
    press_run := FALSE;
END_CASE;

END_FUNCTION_BLOCK
