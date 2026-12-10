FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  state : INT := 0;        (* 0=ready, 1=left first, 2=right first, 3=run, 4=lockout *)
  delay_count : INT := 0;  (* 100 ms scan cycles; 5 cycles = 0.5 s *)
END_VAR

CASE state OF
  0: (* Ready: both buttons are released *)
    press_run := FALSE;
    delay_count := 0;
    IF left_pb AND right_pb THEN
      state := 3;
      press_run := TRUE;
    ELSIF left_pb THEN
      state := 1;
    ELSIF right_pb THEN
      state := 2;
    END_IF;

  1: (* Left button pressed first, waiting for right button *)
    press_run := FALSE;
    IF left_pb AND right_pb THEN
      state := 3;
      press_run := TRUE;
      delay_count := 0;
    ELSIF left_pb THEN
      delay_count := delay_count + 1;
      IF delay_count >= 5 THEN
        state := 4;
        delay_count := 0;
      END_IF;
    ELSE
      delay_count := 0;
      IF right_pb THEN
        state := 2;
      ELSE
        state := 0;
      END_IF;
    END_IF;

  2: (* Right button pressed first, waiting for left button *)
    press_run := FALSE;
    IF left_pb AND right_pb THEN
      state := 3;
      press_run := TRUE;
      delay_count := 0;
    ELSIF right_pb THEN
      delay_count := delay_count + 1;
      IF delay_count >= 5 THEN
        state := 4;
        delay_count := 0;
      END_IF;
    ELSE
      delay_count := 0;
      IF left_pb THEN
        state := 1;
      ELSE
        state := 0;
      END_IF;
    END_IF;

  3: (* Press running *)
    IF left_pb AND right_pb THEN
      press_run := TRUE;
    ELSE
      press_run := FALSE;
      delay_count := 0;
      IF left_pb OR right_pb THEN
        state := 4;
      ELSE
        state := 0;
      END_IF;
    END_IF;

  4: (* Lockout: wait until both buttons are released *)
    press_run := FALSE;
    delay_count := 0;
    IF NOT left_pb AND NOT right_pb THEN
      state := 0;
    END_IF;

ELSE
  state := 0;
  press_run := FALSE;
  delay_count := 0;
END_CASE;

END_FUNCTION_BLOCK
