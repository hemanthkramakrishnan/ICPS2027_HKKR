FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  state : USINT := 0;
  elapsed_scans : USINT := 0;
  (* States: 0 = locked, 1 = armed, 2 = left first,
             3 = right first, 4 = running.
     Five 100 ms scan intervals equal 0.5 seconds. *)
END_VAR

(* Both buttons must be released before initial start or restart. *)
IF NOT left_pb AND NOT right_pb THEN
  state := 1;
  elapsed_scans := 0;
ELSE
  CASE state OF
    0:
      (* Locked until both buttons are released. *)
      elapsed_scans := 0;

    1:
      elapsed_scans := 0;
      IF left_pb AND right_pb THEN
        state := 4;
      ELSIF left_pb THEN
        state := 2;
      ELSE
        state := 3;
      END_IF;

    2, 3:
      elapsed_scans := elapsed_scans + 1;

      (* The first button must remain held. *)
      IF ((state = 2) AND NOT left_pb)
         OR ((state = 3) AND NOT right_pb) THEN
        state := 0;
      ELSIF left_pb AND right_pb AND (elapsed_scans <= 5) THEN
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

(* De-energize in the same scan that either release is detected. *)
press_run := (state = 4) AND left_pb AND right_pb;

(* Actual press safeguarding requires safety-rated hardware and
   validated safety logic; this example alone is not a safety system. *)
END_FUNCTION_BLOCK
