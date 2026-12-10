FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;   (* TRUE while start pushbutton is held *)
  stop_pb  : BOOL;   (* TRUE while stop pushbutton is pressed *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;   (* Run command for pump P-109 *)
END_VAR
VAR
  tonStartDelay : TON;   (* 5 s hold-to-start delay *)
END_VAR

(* Start delay timer:
   - only times while start_pb is held continuously
   - releasing start_pb resets the timer (cancels the start)
   - stop_pb inhibits/resets the timer (stop has priority)
   - not needed once the pump is already running *)
tonStartDelay(IN := start_pb AND NOT stop_pb AND NOT pump_run,
              PT := T#5S);

(* Run latch with stop priority *)
IF stop_pb THEN
  pump_run := FALSE;
ELSIF tonStartDelay.Q THEN
  pump_run := TRUE;
END_IF;

END_FUNCTION_BLOCK
