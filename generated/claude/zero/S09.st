FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;
  stop_pb : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  tonStartDelay : TON;   (* 5 s hold-to-start delay *)
  runLatch      : BOOL;  (* internal run seal-in *)
END_VAR

(* Start delay timer: runs only while start is held, stop is not pressed,
   and the pump is not already running. Releasing start_pb (or pressing
   stop_pb) before 5 s resets the timer and cancels the start. *)
tonStartDelay(IN := start_pb AND NOT stop_pb AND NOT runLatch,
              PT := T#5S);

(* Seal-in logic with stop priority *)
IF stop_pb THEN
  runLatch := FALSE;
ELSIF tonStartDelay.Q THEN
  runLatch := TRUE;
END_IF;

(* Drive output, stop always takes priority *)
pump_run := runLatch AND NOT stop_pb;

END_FUNCTION_BLOCK
