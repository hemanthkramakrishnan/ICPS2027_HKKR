FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  state : INT := 0;          // 0=ready, 1=left waiting, 2=right waiting, 3=running, 4=wait release
  pending_cycles : INT := 0; // 100 ms cycles, 5 cycles = 0.5 s
END_VAR

CASE state OF
  0:
    IF left_pb AND right_pb THEN
      state := 3;
    ELSIF left_pb THEN
      state := 1;
      pending_cycles := 0;
    ELSIF right_pb THEN
      state := 2;
      pending_cycles := 0;
    END_IF;

  1:
    IF NOT left_pb THEN
      IF right_pb THEN
        state := 4;
      ELSE
        state := 0;
      END_IF;
    ELSIF right_pb THEN
      IF pending_cycles < 5 THEN
        state := 3;
      ELSE
        state := 4;
      END_IF;
    ELSE
      pending_cycles := pending_cycles + 1;
      IF pending_cycles >= 5 THEN
        state := 4;
      END_IF;
    END_IF;

  2:
    IF NOT right_pb THEN
      IF left_pb THEN
        state := 4;
      ELSE
        state := 0;
      END_IF;
    ELSIF left_pb THEN
      IF pending_cycles < 5 THEN
        state := 3;
      ELSE
        state := 4;
      END_IF;
    ELSE
      pending_cycles := pending_cycles + 1;
      IF pending_cycles >= 5 THEN
        state := 4;
      END_IF;
    END_IF;

  3:
    IF NOT (left_pb AND right_pb) THEN
      IF left_pb OR right_pb THEN
        state := 4;
      ELSE
        state := 0;
      END_IF;
    END_IF;

  4:
    IF NOT left_pb AND NOT right_pb THEN
      state := 0;
    END_IF;
END_CASE;

press_run := (state = 3);

END_FUNCTION_BLOCK
