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
  (* Start delay timer: only times while start_pb is held and stop_pb is not pressed.
     Releasing start_pb before 5 s resets the timer and cancels the start. *)
  startDelay(IN := start_pb AND NOT stop_pb AND NOT pump_run, PT := T#5s);

  (* Seal-in latch with stop priority *)
  IF stop_pb THEN
    pump_run := FALSE;
  ELSIF startDelay.Q THEN
    pump_run := TRUE;
  END_IF;
END_FUNCTION_BLOCK
