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
  (* Time how long start_pb is held. The timer resets if start_pb is
     released early, or if stop_pb is pressed (stop has priority). *)
  startDelay(IN := start_pb AND NOT stop_pb, PT := T#5s);

  (* Seal in once the delay has finished. stop_pb always breaks the seal. *)
  pump_run := (startDelay.Q OR pump_run) AND NOT stop_pb;
END_FUNCTION_BLOCK
