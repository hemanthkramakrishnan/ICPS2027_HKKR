FUNCTION_BLOCK PumpStartDelay
VAR_INPUT
  start_pb : BOOL;   (* Start pushbutton, TRUE while pressed *)
  stop_pb  : BOOL;   (* Stop pushbutton, TRUE while pressed - always has priority *)
END_VAR
VAR_OUTPUT
  pump_run : BOOL;   (* Run command for pump P-109 *)
END_VAR
VAR
  tonStartDelay : TON;              (* Start hold-to-start delay timer *)
  tStartDelay   : TIME := T#5S;     (* Required hold time *)
END_VAR

(* Start delay timer:
   - only times while start_pb is held
   - is reset immediately if start_pb is released (cancels the start)
   - is inhibited while stop_pb is pressed (stop priority)
   - is not needed once the pump is already running *)
tonStartDelay(IN := start_pb AND NOT stop_pb AND NOT pump_run,
              PT := tStartDelay);

(* Seal-in logic with stop priority *)
IF stop_pb THEN
  pump_run := FALSE;
ELSIF tonStartDelay.Q THEN
  pump_run := TRUE;
END_IF;

END_FUNCTION_BLOCK
