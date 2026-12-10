FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;
  stop_pb : BOOL;
END_VAR
VAR_OUTPUT
  pump_run : BOOL;
END_VAR
VAR
  startDelay : TON;
END_VAR

startDelay(
  IN := start_pb AND NOT stop_pb AND NOT pump_run,
  PT := T#5s
);

pump_run := (pump_run OR startDelay.Q) AND NOT stop_pb;

END_FUNCTION_BLOCK
