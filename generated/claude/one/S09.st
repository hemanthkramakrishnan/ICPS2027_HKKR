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
  (* Start delay: start_pb must be held continuously for 5 s.
     Releasing start_pb or pressing stop_pb resets the timer. *)
  startDelay(IN := start_pb AND NOT stop_pb, PT := T#5s);

  (* Seal-in latch with stop priority *)
  IF stop_pb THEN
    pump_run := FALSE;
  ELSIF startDelay.Q THEN
    pump_run := TRUE;
  END_IF;
END_FUNCTION_BLOCK
