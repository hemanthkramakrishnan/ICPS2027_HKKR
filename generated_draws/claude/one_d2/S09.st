FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;
  stop_pb  : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  startDelay : TON;
END_VAR
  (* The on-delay timer runs only while start_pb is held and stop_pb is not pressed.
     Releasing start_pb (or pressing stop_pb) before 5 s resets the timer and cancels the start. *)
  startDelay(IN := start_pb AND NOT stop_pb, PT := T#5s);

  (* Seal-in latch. stop_pb always takes priority. *)
  pump_run := (startDelay.Q OR pump_run) AND NOT stop_pb;
END_FUNCTION_BLOCK
