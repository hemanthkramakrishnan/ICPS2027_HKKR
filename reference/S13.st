(* S13 - Two-hand control
   Human reference program (RO4). Written by HK from the narrative and interface only,
   the same information the AI models received. Do not edit the interface.

   Narrative:
   Press P-113 is operated by two buttons, left_pb and right_pb. The press may start only if both
   buttons are pressed within 0.5 seconds of each other. If either button is released, the press
   stops immediately. To start again, both buttons must first be released.

   Called once per scan cycle (100 ms).
   Written on: 2026-11-03   Time taken: 15 min
*)
FUNCTION_BLOCK TwoHandControl
VAR_INPUT
  left_pb : BOOL;
  right_pb : BOOL;
END_VAR
VAR_OUTPUT
  press_run : BOOL;
END_VAR
VAR
  r_trig_left  : R_TRIG;
  r_trig_right : R_TRIG;
  tmr_sync     : TON;
  sync_active  : BOOL;
  ready_to_arm : BOOL := TRUE;
END_VAR

r_trig_left(CLK := left_pb);
r_trig_right(CLK := right_pb);

IF NOT left_pb AND NOT right_pb THEN
  ready_to_arm := TRUE;
END_IF;

IF ready_to_arm AND (r_trig_left.Q OR r_trig_right.Q) THEN
  sync_active  := TRUE;
  ready_to_arm := FALSE;
END_IF;

tmr_sync(IN := sync_active, PT := T#500MS);

IF tmr_sync.Q THEN
  sync_active := FALSE;
END_IF;

IF sync_active AND left_pb AND right_pb THEN
  press_run   := TRUE;
  sync_active := FALSE;  
END_IF;

IF NOT left_pb OR NOT right_pb THEN
  press_run := FALSE;
END_IF;

END_FUNCTION_BLOCK
